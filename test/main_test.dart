import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/repositories/settings_repository.dart';
import 'package:noor/main.dart';

void main() {
  group('NoorApp reacts live to settingsProvider', () {
    testWidgets(
        'theme_mode set to dark reaches the real MaterialApp.themeMode '
        '(not just the provider\'s own state)', (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await SettingsRepository(db).setSetting('theme_mode', 'dark');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const NoorApp(),
        ),
      );
      // Flush the splash screen's own navigation timer so it doesn't leak
      // a pending Timer past this test (same pattern as widget_test.dart).
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pumpAndSettle();

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.dark);
    });

    testWidgets('defaults to ThemeMode.system when nothing is set',
        (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const NoorApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pumpAndSettle();

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.system);
    });
  });

  group('AppTextScaleWrapper', () {
    Future<Size> renderedSizeAt(WidgetTester tester, double fontScale) async {
      await tester.pumpWidget(
        MaterialApp(
          // Center gives the Text loose (not tight/stretched) constraints
          // so its rendered box reflects its own intrinsic content size.
          home: Center(
            child: AppTextScaleWrapper(
              fontScale: fontScale,
              // A single character avoids any line-wrap ambiguity —
              // wrapped multi-line text's rendered width gets bounded by
              // the parent's max-width constraint rather than growing
              // with scale, which would make a width assertion unreliable.
              child: const Text(
                'ন',
                key: ValueKey('sample'),
                style: TextStyle(fontSize: 20),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byKey(const ValueKey('sample')));
    }

    testWidgets(
        'fontScale measurably changes the RENDERED text size, not just a '
        'saved number', (tester) async {
      final small = await renderedSizeAt(tester, 0.85);
      final normal = await renderedSizeAt(tester, 1.0);
      final large = await renderedSizeAt(tester, 1.3);

      expect(normal.height, greaterThan(small.height));
      expect(large.height, greaterThan(normal.height));
      expect(large.width, greaterThan(small.width));
    });

    testWidgets('composes with (does not clobber) an existing ambient '
        'text scale', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: MaterialApp(
            home: AppTextScaleWrapper(
              fontScale: 1.3,
              child: Builder(
                builder: (context) {
                  return Text(
                    MediaQuery.textScalerOf(context).scale(1.0).toString(),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text((2.0 * 1.3).toString()), findsOneWidget);
    });
  });
}
