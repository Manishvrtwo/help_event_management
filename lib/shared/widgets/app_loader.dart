import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class AppLoader extends StatelessWidget {
  final bool fullScreen;

  const AppLoader({super.key}) : fullScreen = true;
  const AppLoader.inline({super.key}) : fullScreen = false;

  @override
  Widget build(BuildContext context) {
    if (!fullScreen) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    return Container(
      color: Colors.black.withOpacity(0.4),
      child: const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );
  }
}
