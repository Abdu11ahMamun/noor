import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DataClassName('Word')
class Words extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get arabic => text()();
  TextColumn get transliteration => text()();
  TextColumn get banglaMeaning => text()();
  TextColumn get englishMeaning => text()();
  TextColumn get root => text().nullable()();
  TextColumn get wordType => text()();
  IntColumn get occurrenceCount => integer()();
  // Free-text caveat for words whose source gives a combined/approximate
  // count (e.g. two grammatical forms summed) — see Phase 2 seed notes.
  TextColumn get occurrenceNote => text().nullable()();
  IntColumn get dayNumber => integer()();
  IntColumn get orderInDay => integer()();
  // Nullable: the source word lists don't attach a per-word curiosity fact
  // (unlike the hand-authored dev seed this replaces) — only some words
  // will have one until a dedicated content pass adds the rest.
  TextColumn get hookFactBn => text().nullable()();
  TextColumn get audioAsset => text().nullable()();
  TextColumn get verificationStatus =>
      text().withDefault(const Constant('unverified'))();
}

@DataClassName('ExampleAyah')
class ExampleAyahs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get wordId => integer().references(Words, #id)();
  IntColumn get surahNo => integer()();
  IntColumn get ayahNo => integer()();
  // Nullable: most words only have a sourced reference POINTER
  // (surah:ayah number) — the full authentic text is only populated where
  // independently verified (currently: the 5 seeded surahs). Never
  // fabricate Quran text to fill these in.
  TextColumn get arabicText => text().nullable()();
  TextColumn get banglaTranslation => text().nullable()();
}

@DataClassName('Refrain')
class Refrains extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get groupId => integer()();
  TextColumn get arabic => text()();
  TextColumn get transliteration => text()();
  TextColumn get bangla => text()();
  TextColumn get english => text()();
  IntColumn get occurrenceCount => integer()();
  IntColumn get refSurah => integer()();
  IntColumn get refAyah => integer()();
  // Nullable: the source ties its teaching note to a GROUP, not to each
  // individual refrain — see RefrainGroups.notesBn for that text.
  TextColumn get teachingNoteBn => text().nullable()();
  TextColumn get verificationStatus =>
      text().withDefault(const Constant('unverified'))();
}

@DataClassName('Name99')
class Names99 extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get position => integer()();
  TextColumn get arabic => text()();
  TextColumn get transliteration => text()();
  TextColumn get bangla => text()();
  TextColumn get english => text()();
  // Nullable: ~74 of the 99 names have no sourced occurrence count yet
  // (see asma-ul-husna-notes-and-sourcing.md) — do not default to 0, that
  // would be indistinguishable from As-Sabur's genuine (disputed) zero.
  IntColumn get occurrenceCount => integer().nullable()();
  TextColumn get refText => text().nullable()();
  TextColumn get hookFactBn => text().nullable()();
  TextColumn get verificationStatus =>
      text().withDefault(const Constant('unverified'))();
}

@DataClassName('Surah')
class Surahs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get surahNo => integer()();
  TextColumn get nameAr => text()();
  TextColumn get nameBn => text()();
  TextColumn get nameMeaningBn => text()();
  IntColumn get ayatCount => integer()();
  TextColumn get revelation => text()();
  TextColumn get contextNoteBn => text()();
}

@DataClassName('SurahWord')
class SurahWords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get surahId => integer().references(Surahs, #id)();
  IntColumn get ayahNo => integer()();
  IntColumn get wordPosition => integer()();
  TextColumn get arabic => text()();
  TextColumn get transliteration => text()();
  TextColumn get banglaGloss => text()();
  TextColumn get root => text().nullable()();
  BoolColumn get isKnownWord => boolean().withDefault(const Constant(false))();
  // The vocab-list word this surah word corresponds to, when the source's
  // "চেনা শব্দ" column names one (the "word bridge" feature). Nullable —
  // many surah words are new vocabulary, and a few sourced links couldn't
  // be resolved to a seeded Word row (see seed_surah_words.dart comments).
  IntColumn get linkedWordId => integer().nullable().references(Words, #id)();
}

@DataClassName('Review')
class Reviews extends Table {
  TextColumn get wordRef => text()();
  IntColumn get bucket => integer()();
  DateTimeColumn get lastReviewedAt => dateTime()();
  DateTimeColumn get nextDueAt => dateTime()();
  IntColumn get totalReviews => integer().withDefault(const Constant(0))();
  IntColumn get totalLapses => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {wordRef};
}

@DataClassName('Session')
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  IntColumn get newLearned => integer()();
  IntColumn get reviewsDone => integer()();
  IntColumn get quizCorrect => integer()();
  IntColumn get quizTotal => integer()();
  IntColumn get secondsSpent => integer()();
}

@DataClassName('Setting')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('BadgeEarned')
class BadgesEarned extends Table {
  TextColumn get badgeId => text()();
  DateTimeColumn get earnedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {badgeId};
}

@DataClassName('DailyPuzzleLogEntry')
class DailyPuzzleLog extends Table {
  /// ISO-8601 calendar date, e.g. '2026-07-11'.
  TextColumn get date => text()();
  BoolColumn get completed => boolean()();
  IntColumn get streakAfter => integer()();

  @override
  Set<Column> get primaryKey => {date};
}

@DataClassName('TasbihSession')
class TasbihSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  IntColumn get count => integer()();
  IntColumn get durationSeconds => integer()();
}

@DataClassName('RefrainGroup')
class RefrainGroups extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get titleBn => text()();
  TextColumn get icon => text()();
  IntColumn get sort => integer()();
  // The group-level "শেখার নোট" (teaching note) from the source file.
  TextColumn get notesBn => text().nullable()();
}

@DataClassName('AyahTranslation')
class AyahTranslations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get surahId => integer().references(Surahs, #id)();
  IntColumn get ayahNo => integer()();
  TextColumn get banglaText => text()();
}

@DriftDatabase(
  tables: [
    Words,
    ExampleAyahs,
    Refrains,
    Names99,
    Surahs,
    SurahWords,
    Reviews,
    Sessions,
    Settings,
    BadgesEarned,
    DailyPuzzleLog,
    TasbihSessions,
    RefrainGroups,
    AyahTranslations,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          // v1 → v2: additive only — new tables, no changes to existing ones.
          // User data (reviews, sessions, settings) must survive untouched.
          if (from < 2) {
            await m.createTable(badgesEarned);
            await m.createTable(dailyPuzzleLog);
            await m.createTable(tasbihSessions);
            await m.createTable(refrainGroups);
          }
          // v2 → v3: relaxes nullability on several CONTENT tables (words,
          // example_ayahs, refrains, names99) and adds columns to
          // refrain_groups/surah_words, to honestly represent source data
          // that is incomplete for some rows (e.g. most of the 99 names
          // lack a sourced occurrence count) rather than inventing values.
          // Per the master spec, content tables are replaced wholesale on
          // a content-version bump and never hold irreplaceable user data,
          // so recreating them here is safe — USER tables (reviews,
          // sessions, settings, badges_earned, daily_puzzle_log,
          // tasbih_sessions) are untouched.
          if (from < 3) {
            await m.deleteTable('words');
            await m.createTable(words);
            await m.deleteTable('example_ayahs');
            await m.createTable(exampleAyahs);
            await m.deleteTable('refrains');
            await m.createTable(refrains);
            await m.deleteTable('refrain_groups');
            await m.createTable(refrainGroups);
            await m.deleteTable('names99');
            await m.createTable(names99);
            await m.deleteTable('surah_words');
            await m.createTable(surahWords);
          }
          // v3 → v4: adds ayah_translations (new CONTENT table, same
          // replace-wholesale-on-bump policy as v2→v3 above). Nothing to
          // delete first since it didn't exist before.
          if (from < 4) {
            await m.createTable(ayahTranslations);
          }
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'noor.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
