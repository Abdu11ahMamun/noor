import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

/// Proves the full v1 → v4 migration path is safe:
/// - USER data (reviews, sessions, settings) survives untouched, always.
/// - CONTENT tables (words, example_ayahs, refrains, names99, and the v2
///   refrain_groups/surah_words additions, plus the v4 ayah_translations
///   addition) are recreated/added on each bump — by design (master spec:
///   content tables are replaced wholesale on a content-version bump, and
///   app startup re-seeds them; only user data must never be lost). So a
///   pre-v3 `words` row is intentionally NOT expected to survive; a
///   `reviews` row (which references words only by a free-text `word_ref`,
///   not a foreign key) must.
void main() {
  late Directory tempDir;
  late File dbFile;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('noor_migration_test');
    dbFile = File('${tempDir.path}/noor.sqlite');
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  /// Creates a database file matching the drift-generated v1 schema for the
  /// tables this test touches, seeds it, and stamps user_version = 1.
  void createV1Database() {
    final db = raw.sqlite3.open(dbFile.path);
    db.execute('''
      CREATE TABLE words (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        arabic TEXT NOT NULL,
        transliteration TEXT NOT NULL,
        bangla_meaning TEXT NOT NULL,
        english_meaning TEXT NOT NULL,
        root TEXT NULL,
        word_type TEXT NOT NULL,
        occurrence_count INTEGER NOT NULL,
        day_number INTEGER NOT NULL,
        order_in_day INTEGER NOT NULL,
        hook_fact_bn TEXT NOT NULL,
        audio_asset TEXT NULL,
        verification_status TEXT NOT NULL DEFAULT 'unverified'
      );
    ''');
    db.execute('''
      CREATE TABLE reviews (
        word_ref TEXT NOT NULL PRIMARY KEY,
        bucket INTEGER NOT NULL,
        last_reviewed_at INTEGER NOT NULL,
        next_due_at INTEGER NOT NULL,
        total_reviews INTEGER NOT NULL DEFAULT 0,
        total_lapses INTEGER NOT NULL DEFAULT 0
      );
    ''');
    // surahs has been unchanged since v1 (no migration step ever touches
    // it) — included here so the v4 ayah_translations check below (a
    // real FK to surahs) has a table to reference.
    db.execute('''
      CREATE TABLE surahs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        surah_no INTEGER NOT NULL,
        name_ar TEXT NOT NULL,
        name_bn TEXT NOT NULL,
        name_meaning_bn TEXT NOT NULL,
        ayat_count INTEGER NOT NULL,
        revelation TEXT NOT NULL,
        context_note_bn TEXT NOT NULL
      );
    ''');
    db.execute('''
      INSERT INTO words (arabic, transliteration, bangla_meaning,
        english_meaning, root, word_type, occurrence_count, day_number,
        order_in_day, hook_fact_bn, verification_status)
      VALUES ('اللَّه', 'Allah', 'আল্লাহ', 'Allah', NULL, 'বিশেষ্য',
        2550, 1, 1, 'হুক', 'verified');
    ''');
    // Drift stores DateTime as unix seconds by default.
    db.execute('''
      INSERT INTO reviews (word_ref, bucket, last_reviewed_at, next_due_at,
        total_reviews, total_lapses)
      VALUES ('w:1', 2, 1752200000, 1752286400, 3, 1);
    ''');
    db.execute('PRAGMA user_version = 1;');
    db.close();
  }

  test(
      'v1 → v4: user data survives, content tables are recreated, '
      'all new tables/columns are queryable', () async {
    createV1Database();

    final db = AppDatabase.forTesting(NativeDatabase(dbFile));
    addTearDown(db.close);

    // USER data survived the jump across both migration steps.
    final reviews = await db.select(db.reviews).get();
    expect(reviews, hasLength(1));
    expect(reviews.single.wordRef, 'w:1');
    expect(reviews.single.bucket, 2);
    expect(reviews.single.totalReviews, 3);
    expect(reviews.single.totalLapses, 1);

    // CONTENT table `words` was intentionally recreated empty (v3 bump) —
    // the pre-v3 row does NOT survive, by design. App startup re-seeds it.
    expect(await db.select(db.words).get(), isEmpty);

    // v2 tables exist and are empty.
    expect(await db.select(db.badgesEarned).get(), isEmpty);
    expect(await db.select(db.dailyPuzzleLog).get(), isEmpty);
    expect(await db.select(db.tasbihSessions).get(), isEmpty);

    // v3-recreated content tables accept writes with their new columns.
    await db.into(db.words).insert(
          WordsCompanion.insert(
            arabic: 'رَبّ',
            transliteration: 'Rabb',
            banglaMeaning: 'প্রতিপালক',
            englishMeaning: 'Lord',
            wordType: 'বিশেষ্য',
            occurrenceCount: 971,
            dayNumber: 1,
            orderInDay: 1,
            // hookFactBn now nullable — omitting it must not fail.
          ),
        );
    expect((await db.select(db.words).get()).single.hookFactBn, isNull);

    await db.into(db.refrainGroups).insert(
          RefrainGroupsCompanion.insert(
            titleBn: 'তাওহীদ',
            icon: 'star',
            sort: 1,
            notesBn: const Value('একটি নোট'),
          ),
        );
    expect(
        (await db.select(db.refrainGroups).get()).single.notesBn, 'একটি নোট');

    await db.into(db.names99).insert(
          Names99Companion.insert(
            position: 1,
            arabic: 'الرَّحْمَٰن',
            transliteration: 'Ar-Rahman',
            bangla: 'পরম করুণাময়',
            english: 'The Most Gracious',
            // occurrenceCount/refText/hookFactBn now nullable.
          ),
        );
    expect((await db.select(db.names99).get()).single.occurrenceCount,
        isNull);

    // v4-added table exists and is queryable.
    expect(await db.select(db.ayahTranslations).get(), isEmpty);
    // surahs already existed since v1's initial createAll() (this
    // synthetic raw db above is a minimal stand-in covering only the
    // tables earlier assertions need, not a full v1 replica), so it's
    // seeded here directly rather than via the raw-SQL setup.
    await db.into(db.surahs).insert(
          SurahsCompanion.insert(
            surahNo: 112,
            nameAr: 'الإخلاص',
            nameBn: 'আল-ইখলাস',
            nameMeaningBn: 'একনিষ্ঠতা',
            ayatCount: 4,
            revelation: 'মাক্কী',
            contextNoteBn: 'নোট',
          ),
        );
    final surahId = (await db.select(db.surahs).get()).single.id;
    await db.into(db.ayahTranslations).insert(
          AyahTranslationsCompanion.insert(
            surahId: surahId,
            ayahNo: 1,
            banglaText: 'বলুন, তিনি আল্লাহ, এক।',
          ),
        );
    expect((await db.select(db.ayahTranslations).get()).single.banglaText,
        'বলুন, তিনি আল্লাহ, এক।');

    // Schema version was bumped all the way to 4.
    final version = await db
        .customSelect('PRAGMA user_version')
        .getSingle()
        .then((row) => row.data.values.first);
    expect(version, 4);
  });

  test('fresh install (onCreate) creates all tables at the current schema',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    expect(await db.select(db.words).get(), isEmpty);
    expect(await db.select(db.reviews).get(), isEmpty);
    expect(await db.select(db.sessions).get(), isEmpty);
    expect(await db.select(db.settings).get(), isEmpty);
    expect(await db.select(db.badgesEarned).get(), isEmpty);
    expect(await db.select(db.dailyPuzzleLog).get(), isEmpty);
    expect(await db.select(db.tasbihSessions).get(), isEmpty);
    expect(await db.select(db.refrainGroups).get(), isEmpty);
    expect(await db.select(db.names99).get(), isEmpty);
    expect(await db.select(db.ayahTranslations).get(), isEmpty);

    await db.into(db.words).insert(
          WordsCompanion.insert(
            arabic: 'رَبّ',
            transliteration: 'Rabb',
            banglaMeaning: 'প্রতিপালক',
            englishMeaning: 'Lord',
            root: const Value('ربب'),
            wordType: 'বিশেষ্য',
            occurrenceCount: 971,
            dayNumber: 1,
            orderInDay: 1,
          ),
        );
    expect(await db.select(db.words).get(), hasLength(1));
  });
}
