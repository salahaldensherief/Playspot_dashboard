import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import '../theme/play_spot_theme.dart';

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final double? trendValue;
  final IconData icon;
  final Color iconColor;
  final String? subtitle;
  final TextDirection? valueTextDirection;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    this.trendValue,
    required this.icon,
    required this.iconColor,
    this.subtitle,
    this.valueTextDirection,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    final bool isPositive = (trendValue ?? 0) >= 0;
    final String trendText =
        '${isPositive ? '+' : ''}${trendValue?.toStringAsFixed(1)}%';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: colors.surface,
        gradient: colors.isDark
            ? null
            : LinearGradient(
                colors: [
                  colors.surface,
                  Color.lerp(colors.surface, iconColor, 0.045)!,
                ],
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
              ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: colors.isDark
              ? colors.border
              : Color.lerp(colors.border, iconColor, 0.22)!,
        ),
        boxShadow: colors.isDark
            ? null
            : [
                BoxShadow(
                  color: iconColor.withValues(alpha: 0.09),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: colors.inkSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  value,
                  textDirection: valueTextDirection,
                  style: TextStyle(
                    color: colors.ink,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                SizedBox(height: 2.h),
                if (subtitle != null) ...[
                  Text(
                    subtitle!,
                    style: TextStyle(color: colors.inkMuted, fontSize: 12),
                  ),
                ] else if (trendValue != null) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPositive ? Icons.trending_up : Icons.trending_down,
                        color: isPositive ? colors.success : colors.danger,
                        size: 13.r,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        trendText,
                        style: TextStyle(
                          color: isPositive ? colors.success : colors.danger,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        AppStrings.vsLastMonth,
                        style: TextStyle(
                          color: colors.inkMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 8.w),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                gradient: colors.isDark
                    ? null
                    : LinearGradient(
                        colors: [
                          iconColor.withValues(alpha: 0.18),
                          iconColor.withValues(alpha: 0.08),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                color: colors.isDark ? iconColor.withValues(alpha: 0.1) : null,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: iconColor.withValues(alpha: 0.28)),
                boxShadow: colors.isDark
                    ? null
                    : [
                        BoxShadow(
                          color: iconColor.withValues(alpha: 0.16),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
              ),
              child: Icon(icon, color: iconColor, size: 22.r),
            ),
          ),
        ],
      ),
    );
  }
}



