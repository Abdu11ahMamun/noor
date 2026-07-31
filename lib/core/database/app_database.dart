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
  IntColumn get dayNumber => integer()();
  IntColumn get orderInDay => integer()();
  TextColumn get hookFactBn => text()();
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
  TextColumn get arabicText => text()();
  TextColumn get banglaTranslation => text()();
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
  TextColumn get teachingNoteBn => text()();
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
  IntColumn get occurrenceCount => integer()();
  TextColumn get refText => text()();
  TextColumn get hookFactBn => text()();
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
  BoolColumn get isKnownWord => boolean().withDefault(const Constant(false))();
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
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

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
