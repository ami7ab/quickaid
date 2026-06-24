import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class QuickAidLogo extends StatelessWidget {
  const QuickAidLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: AppColors.sageGreen,
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Icon(
        Icons.check_rounded,
        color: AppColors.white,
        size: 42,
      ),
    );
  }
}