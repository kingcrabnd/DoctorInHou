import 'package:flutter/material.dart';

import 'package:doctor_in_hou/core/theme/app_colors.dart';

/// Rounded avatar displaying doctor initials with an optional verified badge.
class DoctorAvatar extends StatelessWidget {
  const DoctorAvatar({
    required this.initials,
    this.backgroundColor,
    this.radius = 24,
    this.isVerified = false,
    this.showOnlineDot = false,
    super.key,
  });

  final String initials;
  final Color? backgroundColor;
  final double radius;
  final bool isVerified;
  final bool showOnlineDot;

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? AppColors.primary;
    final badgeSize = radius * 0.68;

    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          CircleAvatar(
            radius: radius,
            backgroundColor: bgColor.withValues(alpha: 0.14),
            child: Text(
              initials,
              style: TextStyle(
                color: bgColor,
                fontWeight: FontWeight.w700,
                fontSize: radius * 0.64,
                letterSpacing: 0.4,
              ),
            ),
          ),
          if (isVerified)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: badgeSize.clamp(16, 24),
                height: badgeSize.clamp(16, 24),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.surface,
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.verified_rounded,
                  size: (badgeSize * 0.62).clamp(10, 15),
                  color: Colors.white,
                ),
              ),
            )
          else if (showOnlineDot)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.surface,
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
