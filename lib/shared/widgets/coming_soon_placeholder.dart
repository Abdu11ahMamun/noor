import 'package:flutter/material.dart';

import '../../core/l10n/strings_bn.dart';

/// Deliberately plain stand-in for pages that are not built yet, so every
/// named route resolves during development. Replaced page-by-page as the
/// sprints in TRACKER.md land.
class ComingSoonPlaceholder extends StatelessWidget {
  const ComingSoonPlaceholder({super.key, required this.pageName});

  final String pageName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(pageName)),
      body: Center(
        child: Text('$pageName — ${S.comingSoon}'),
      ),
    );
  }
}
