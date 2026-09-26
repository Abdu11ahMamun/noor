import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/about/about_screen.dart';

void main() {
  Future<void> pumpScreen(
    WidgetTester tester, {
    Future<bool> Function(Uri)? launchOverride,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AboutScreen(launchOverride: launchOverride),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders app name, mission statement, sources, and version',
      (tester) async {
    await pumpScreen(tester);

    expect(find.text(S.appName), findsWidgets); // heading + AppBar title
    expect(find.text(S.missionStatement), findsOneWidget);
    expect(find.text(S.sourcesHeading), findsOneWidget);
    expect(find.text(S.sourceQuranicCorpus), findsOneWidget);
    expect(find.text(S.sourceWordlistBasis), findsOneWidget);
    expect(find.text(S.contentReviewNote), findsOneWidget);
    expect(find.text('${S.versionLabel}: ${S.versionNumber}'), findsOneWidget);
  });

  testWidgets('the report-error button is positioned near the top, not '
      'buried at the bottom', (tester) async {
    await pumpScreen(tester);

    final buttonY = tester
        .getTopLeft(find.byKey(const ValueKey('report_error_button')))
        .dy;
    final sourcesY =
        tester.getTopLeft(find.text(S.sourcesHeading)).dy;

    expect(buttonY, lessThan(sourcesY),
        reason: 'the report button must render above the sources section');
  });

  testWidgets('tapping ভুল রিপোর্ট করুন attempts to launch a mailto link '
      'with the correct subject', (tester) async {
    Uri? captured;
    await pumpScreen(
      tester,
      launchOverride: (uri) async {
        captured = uri;
        return true;
      },
    );

    await tester.tap(find.byKey(const ValueKey('report_error_button')));
    await tester.pumpAndSettle();

    expect(captured, isNotNull);
    expect(captured!.scheme, 'mailto');
    expect(captured!.path, 'almamun613@gmail.com');
    expect(captured!.queryParameters['subject'], S.reportErrorSubject);
  });

  testWidgets('renders without error in dark theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.dark,
        home: const AboutScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
