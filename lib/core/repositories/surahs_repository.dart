import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';

/// One surah word plus its DYNAMIC known-status (from the live reviews
/// table), as distinct from [SurahWord.isKnownWord] — a static flag baked
/// in at seed time from whether the source cited a vocab-list link at
/// all, not whether the user currently knows that word. [AyahSpark]
/// needs the dynamic version, so this wraps rather than reuses the field.
class AyahSparkWord {
  const AyahSparkWord({required this.word, required this.isKnown});

  final SurahWord word;

  /// True only if [word.linkedWordId] is non-null AND that word's review
  /// bucket is >= 2. Words with no vocab-list link (particles, proper
  /// nouns) are always false — they're not tracked, so they can't be
  /// "known" in the app's sense.
  final bool isKnown;
}

class AyahSpark {
  const AyahSpark({
    required this.surahId,
    required this.ayahNo,
    required this.words,
    required this.banglaTranslation,
    required this.surahNameBn,
    required this.surahNo,
  });

  final int surahId;
  final int ayahNo;

  /// In wordPosition order.
  final List<AyahSparkWord> words;

  final String banglaTranslation;
  final String surahNameBn;
  final int surahNo;
}

/// One ayah picked for the Word Scramble game (TRACKER Sprint 6.1) — the
/// user reconstructs it from shuffled word tiles.
class ScrambleAyah {
  const ScrambleAyah({
    required this.surahId,
    required this.ayahNo,
    required this.wordsInOrder,
    required this.banglaTranslation,
  });

  final int surahId;
  final int ayahNo;

  /// Every word in the ayah, in wordPosition order (includes unlinked
  /// particles/proper-nouns too — the puzzle reconstructs the actual ayah
  /// text, not just the vocab-tracked subset).
  final List<SurahWord> wordsInOrder;

  final String banglaTranslation;
}

class SurahsRepository {
  SurahsRepository(this._db);

  final AppDatabase _db;

  Future<List<Surah>> getAllSurahs() {
    return (_db.select(_db.surahs)
          ..orderBy([(s) => OrderingTerm.asc(s.surahNo)]))
        .get();
  }

  Future<Surah?> getSurahById(int id) {
    return (_db.select(_db.surahs)..where((s) => s.id.equals(id)))
        .getSingleOrNull();
  }

  Future<List<SurahWord>> getSurahWords(int surahId) {
    return (_db.select(_db.surahWords)
          ..where((w) => w.surahId.equals(surahId))
          ..orderBy([
            (w) => OrderingTerm.asc(w.ayahNo),
            (w) => OrderingTerm.asc(w.wordPosition),
          ]))
        .get();
  }

  Future<AyahTranslation?> getAyahTranslation(int surahId, int ayahNo) {
    return (_db.select(_db.ayahTranslations)
          ..where((t) => t.surahId.equals(surahId) & t.ayahNo.equals(ayahNo)))
        .getSingleOrNull();
  }

  /// The "known-word %" threshold for an ayah to qualify as today's spark
  /// (master spec §Home: "≥60% of word lemmas are in the user's learned
  /// set").
  static const double _knownRatioThreshold = 0.6;

  /// Picks the best "I can read this!" ayah: the one with the highest
  /// fraction of known words, at least 60%, shortest-ayah tiebreak.
  /// Returns null if nothing qualifies yet (e.g. a brand-new user).
  Future<AyahSpark?> getDailyAyahSpark() async {
    final allSurahWords = await _db.select(_db.surahWords).get();
    if (allSurahWords.isEmpty) return null;

    final reviews = await _db.select(_db.reviews).get();
    final bucketByRef = {for (final r in reviews) r.wordRef: r.bucket};
    bool isKnown(SurahWord w) {
      if (w.linkedWordId == null) return false;
      final bucket = bucketByRef['w:${w.linkedWordId}'];
      return bucket != null && bucket >= 2;
    }

    final byAyah = <(int, int), List<SurahWord>>{};
    for (final w in allSurahWords) {
      byAyah.putIfAbsent((w.surahId, w.ayahNo), () => []).add(w);
    }

    (int, int)? bestKey;
    double bestRatio = -1;
    int bestLength = 0;

    for (final entry in byAyah.entries) {
      final words = entry.value;
      final eligible = words.where((w) => w.linkedWordId != null).toList();
      if (eligible.isEmpty) continue; // no vocab-linked words → can't rate

      final knownCount = eligible.where(isKnown).length;
      final ratio = knownCount / eligible.length;
      if (ratio < _knownRatioThreshold) continue;

      final isBetter = ratio > bestRatio ||
          (ratio == bestRatio && words.length < bestLength);
      if (isBetter) {
        bestKey = entry.key;
        bestRatio = ratio;
        bestLength = words.length;
      }
    }

    if (bestKey == null) return null;

    final (surahId, ayahNo) = bestKey;
    final words = byAyah[bestKey]!
      ..sort((a, b) => a.wordPosition.compareTo(b.wordPosition));

    final surah = await getSurahById(surahId);
    final translationRow = await (_db.select(_db.ayahTranslations)
          ..where(
            (t) => t.surahId.equals(surahId) & t.ayahNo.equals(ayahNo),
          ))
        .getSingleOrNull();

    return AyahSpark(
      surahId: surahId,
      ayahNo: ayahNo,
      words: [
        for (final w in words) AyahSparkWord(word: w, isKnown: isKnown(w)),
      ],
      banglaTranslation: translationRow?.banglaText ?? '',
      surahNameBn: surah?.nameBn ?? '',
      surahNo: surah?.surahNo ?? 0,
    );
  }

  /// Total seeded surahs — the Learn Hub segment card's denominator
  /// (TRACKER Sprint 4.1).
  Future<int> getTotalSurahCount() async => (await getAllSurahs()).length;

  /// Count of "completed" surahs: every `surah_words` row that HAS a
  /// `linkedWordId` is at bucket >= 2. A surah with zero linked words
  /// never counts as completed — otherwise it would vacuously pass (an
  /// empty `every()` is true), which would be wrong: no vocabulary was
  /// actually learned from it.
  Future<int> getCompletedSurahCount() async {
    final surahs = await getAllSurahs();
    final allSurahWords = await _db.select(_db.surahWords).get();
    final reviews = await _db.select(_db.reviews).get();
    final bucketByRef = {for (final r in reviews) r.wordRef: r.bucket};

    var completed = 0;
    for (final surah in surahs) {
      final linked = allSurahWords
          .where((w) => w.surahId == surah.id && w.linkedWordId != null)
          .toList();
      if (linked.isEmpty) continue; // vacuous-truth guard — never completed

      final allKnown = linked.every((w) {
        final bucket = bucketByRef['w:${w.linkedWordId}'];
        return bucket != null && bucket >= 2;
      });
      if (allKnown) completed++;
    }
    return completed;
  }

  /// Percent of [surahId]'s vocab-linked words that are known (bucket >=
  /// 2) — the Surah Reader's completion-card stat (TRACKER Sprint 4.3).
  /// Same known-word definition as [getDailyAyahSpark]/
  /// [getCompletedSurahCount]: words with no `linkedWordId` are excluded
  /// from both the numerator AND the denominator (not counted as
  /// "unknown") — this only measures vocabulary genuinely tracked by the
  /// SRS, not raw word coverage of the ayah text.
  Future<double> getSurahKnownPercent(int surahId) async {
    final words = await getSurahWords(surahId);
    final linked = words.where((w) => w.linkedWordId != null).toList();
    if (linked.isEmpty) return 0.0;

    final reviews = await _db.select(_db.reviews).get();
    final bucketByRef = {for (final r in reviews) r.wordRef: r.bucket};

    final knownCount = linked.where((w) {
      final bucket = bucketByRef['w:${w.linkedWordId}'];
      return bucket != null && bucket >= 2;
    }).length;

    return (knownCount / linked.length) * 100;
  }

  /// Picks a random ayah eligible for the Word Scramble game (TRACKER
  /// Sprint 6.1): at least [minKnownRatio] (default 80%, per the master
  /// spec's design intent) of its vocab-linked words are known, using the
  /// SAME known-word definition as [getSurahKnownPercent]/
  /// [getDailyAyahSpark] (unlinked words excluded from both numerator and
  /// denominator — not a third definition of "known"). Ayahs with no
  /// vocab-linked words at all can't be rated and are skipped, same as
  /// those two methods.
  ///
  /// Also requires at least 2 total words in the ayah (linked or not) — a
  /// 1-word ayah can't be meaningfully scrambled.
  ///
  /// Returns null if nothing qualifies — callers must handle this
  /// gracefully (an empty-state message), NOT lower the threshold or
  /// fabricate a fallback ayah.
  Future<ScrambleAyah?> getRandomScrambleAyah({
    double minKnownRatio = 0.8,
  }) async {
    final allSurahWords = await _db.select(_db.surahWords).get();
    if (allSurahWords.isEmpty) return null;

    final reviews = await _db.select(_db.reviews).get();
    final bucketByRef = {for (final r in reviews) r.wordRef: r.bucket};
    bool isKnown(SurahWord w) {
      if (w.linkedWordId == null) return false;
      final bucket = bucketByRef['w:${w.linkedWordId}'];
      return bucket != null && bucket >= 2;
    }

    final byAyah = <(int, int), List<SurahWord>>{};
    for (final w in allSurahWords) {
      byAyah.putIfAbsent((w.surahId, w.ayahNo), () => []).add(w);
    }

    final qualifying = <(int, int)>[];
    for (final entry in byAyah.entries) {
      final words = entry.value;
      if (words.length < 2) continue; // can't meaningfully scramble

      final eligible = words.where((w) => w.linkedWordId != null).toList();
      if (eligible.isEmpty) continue; // nothing to rate

      final knownCount = eligible.where(isKnown).length;
      final ratio = knownCount / eligible.length;
      if (ratio < minKnownRatio) continue;

      qualifying.add(entry.key);
    }

    if (qualifying.isEmpty) return null;

    final chosenKey = qualifying[Random().nextInt(qualifying.length)];
    final (surahId, ayahNo) = chosenKey;
    final words = byAyah[chosenKey]!
      ..sort((a, b) => a.wordPosition.compareTo(b.wordPosition));

    final translationRow = await getAyahTranslation(surahId, ayahNo);

    return ScrambleAyah(
      surahId: surahId,
      ayahNo: ayahNo,
      wordsInOrder: words,
      banglaTranslation: translationRow?.banglaText ?? '',
    );
  }
}

final surahsRepositoryProvider = Provider<SurahsRepository>(
  (ref) => SurahsRepository(ref.watch(databaseProvider)),
);
