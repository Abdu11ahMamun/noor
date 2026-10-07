import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Regression guard (Sprint 7.4): screens and shared widgets must resolve
/// color through `context.noor` (NoorColors), not by reaching for a
/// light-only `AppColors` token — those render unchanged in dark mode
/// (see docs/dark_mode_audit.md: ink on darkSurface measured 1.06:1).
///
/// `sage` and `goldLight` are deliberately NOT guarded: both were measured
/// fine in both themes (sage 4.28:1 on darkSurface; goldLight is the same
/// hex as darkGold), so no theme token would add anything.
///
/// Every allowlist entry below is a reviewed, deliberate exception — add a
/// new one only with a reason, never to silence a real dark-mode bug.
final _lightOnly = RegExp(
  r'AppColors\.(parchmentBright|parchmentDeep|parchment|inkSoft|ink|tealDeep|teal|gold|rubric)\b',
);

/// file (relative to repo root) -> tokens permitted in it, with the reason.
const _allowlist = <String, Set<String>>{
  // _SharePreviewCard is the exported/shared PNG — intentionally a fixed
  // branded light card regardless of the sharer's theme.
  'lib/features/journey/share_card_screen.dart': {
    'parchmentBright',
    'parchmentDeep',
    'teal',
    'ink',
    'inkSoft',
  },
  // Check icon on the always-gold/darkGold completed circle (ink reads
  // 5.07:1 / 7.94:1 on both; white measured 2.07:1 on darkGold) and the
  // near-white day number on the teal/darkTeal current-day circle.
  'lib/features/day_path/day_path_screen.dart': {'ink', 'parchmentBright'},
  // Decorative coverage-bar gradient; both stops clear 3:1 on both tracks.
  'lib/features/home/home_screen.dart': {'gold'},
};

void main() {
  test('no light-only AppColors tokens in lib/features or lib/shared '
      'outside the reviewed allowlist', () {
    final offenders = <String>[];

    for (final root in ['lib/features', 'lib/shared']) {
      for (final entity in Directory(root).listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final path = entity.path;
        final allowed = _allowlist[path] ?? const <String>{};
        final lines = entity.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i].trimLeft();
          if (line.startsWith('//')) continue;
          for (final m in _lightOnly.allMatches(lines[i])) {
            final token = m.group(1)!;
            if (!allowed.contains(token)) {
              offenders.add('$path:${i + 1} uses AppColors.$token');
            }
          }
        }
      }
    }

    expect(offenders, isEmpty,
        reason: 'Use context.noor.<token> (lib/core/theme/noor_colors.dart) '
            'instead of a light-only AppColors token:\n${offenders.join('\n')}');
  });

  test('brand gold is never used as a TEXT color (use goldText) outside the '
      'reviewed large-numeral exceptions', () {
    // Brand `gold` measures 2.80:1 on parchment / 3.18:1 on cards in light
    // mode — fills, borders, icons only. Large (>= 28sp bold) numerals on
    // cardBg are the sole reviewed exception.
    final goldAsText = RegExp(r'\.colored\(\s*(?:_?palette\.gold|noor\.gold|gold)\s*\)');
    const exceptions = {
      'lib/features/home/home_tasbih_card.dart',
      'lib/features/flashcard/flashcard_screen.dart',
      'lib/features/surahs/surah_reader_screen.dart',
    };
    final offenders = <String>[];
    for (final root in ['lib/features', 'lib/shared']) {
      for (final e in Directory(root).listSync(recursive: true)) {
        if (e is! File || !e.path.endsWith('.dart')) continue;
        if (exceptions.contains(e.path)) continue;
        if (goldAsText.hasMatch(e.readAsStringSync())) offenders.add(e.path);
      }
    }
    expect(offenders, isEmpty,
        reason: 'Gold text must use context.noor.goldText:\n${offenders.join('\n')}');
  });

  test('allowlist entries still point at real files (no stale exceptions)',
      () {
    for (final path in _allowlist.keys) {
      expect(File(path).existsSync(), isTrue, reason: '$path was removed');
    }
  });
}
