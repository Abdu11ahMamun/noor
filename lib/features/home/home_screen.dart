import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.parchment,
      body: Center(
        child: Text(
          'হোম — শীঘ্রই আসছে',
          style: TextStyle(
            fontFamily: 'NotoSansBengali',
            fontSize: 16,
            color: AppColors.inkSoft,
          ),
        ),
      ),
    );
  }
}
