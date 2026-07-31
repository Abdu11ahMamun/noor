import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

/// Proves the v1 → v2 migration is non-destructive: a database created with
/// the v1 schema (words + reviews + user data) is opened by the current
/// AppDatabase, and the old rows must survive while the four new tables
/// (badges_earned, daily_puzzle_log, tasbih_sessions, refrain_groups)
/// become queryable.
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
    db.dispose();
  }

  test('v1 data survives the migration and new tables are queryable',
      () async {
    createV1Database();

    final db = AppDatabase.forTesting(NativeDatabase(dbFile));
    addTearDown(db.close);

    // Old data survived.
    final words = await db.select(db.words).get();
    expect(words, hasLength(1));
    expect(words.single.arabic, 'اللَّه');
    expect(words.single.banglaMeaning, 'আল্লাহ');

    final reviews = await db.select(db.reviews).get();
    expect(reviews, hasLength(1));
    expect(reviews.single.wordRef, 'w:1');
    expect(reviews.single.bucket, 2);
    expect(reviews.single.totalReviews, 3);
    expect(reviews.single.totalLapses, 1);

    // New tables exist, are empty, and accept writes.
    expect(await db.select(db.badgesEarned).get(), isEmpty);
    expect(await db.select(db.dailyPuzzleLog).get(), isEmpty);
    expect(await db.select(db.tasbihSessions).get(), isEmpty);
    expect(await db.select(db.refrainGroups).get(), isEmpty);

    await db.into(db.badgesEarned).insert(
          BadgesEarnedCompanion.insert(
            badgeId: 'first_sprout',
            earnedAt: DateTime(2026, 7, 11),
          ),
        );
    await db.into(db.dailyPuzzleLog).insert(
          DailyPuzzleLogCompanion.insert(
            date: '2026-07-11',
            completed: true,
            streakAfter: 1,
          ),
        );
    await db.into(db.tasbihSessions).insert(
          TasbihSessionsCompanion.insert(
            date: DateTime(2026, 7, 11),
            count: 33,
            durationSeconds: 120,
          ),
        );
    await db.into(db.refrainGroups).insert(
          RefrainGroupsCompanion.insert(
            titleBn: 'তাওহীদ',
            icon: 'star',
            sort: 1,
          ),
        );

    expect((await db.select(db.badgesEarned).get()).single.badgeId,
        'first_sprout');
    expect((await db.select(db.dailyPuzzleLog).get()).single.completed, true);
    expect((await db.select(db.tasbihSessions).get()).single.count, 33);
    expect(
        (await db.select(db.refrainGroups).get()).single.titleBn, 'তাওহীদ');

    // Schema version was bumped.
    final version = await db
        .customSelect('PRAGMA user_version')
        .getSingle()
        .then((row) => row.data.values.first);
    expect(version, 2);
  });

  test('fresh install (onCreate) creates all tables including new ones',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    // Every table queryable on a fresh v2 database.
    expect(await db.select(db.words).get(), isEmpty);
    expect(await db.select(db.reviews).get(), isEmpty);
    expect(await db.select(db.sessions).get(), isEmpty);
    expect(await db.select(db.settings).get(), isEmpty);
    expect(await db.select(db.badgesEarned).get(), isEmpty);
    expect(await db.select(db.dailyPuzzleLog).get(), isEmpty);
    expect(await db.select(db.tasbihSessions).get(), isEmpty);
    expect(await db.select(db.refrainGroups).get(), isEmpty);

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
            hookFactBn: 'হুক',
          ),
        );
    expect(await db.select(db.words).get(), hasLength(1));
  });
}
