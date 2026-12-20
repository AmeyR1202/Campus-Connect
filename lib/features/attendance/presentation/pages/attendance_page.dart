import 'package:auto_route/auto_route.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

@RoutePage()
class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pureWhite,
      body: Center(
        child: Text(
          'Attendance coming soon',
          style: context.typo.bodyMuted.copyWith(color: AppColors.stoneGrey),
        ),
      ),
    );
  }
}

