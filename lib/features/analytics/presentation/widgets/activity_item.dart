import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';

class ActivityItem extends StatelessWidget {
  final String user;
  final String action;
  final String target;
  final String time;
  final IconData icon;
  final Color iconColor;

  const ActivityItem({
    super.key,
    required this.user,
    required this.action,
    required this.target,
    required this.time,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = PlaySpotColors.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 16.r),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  textScaler: MediaQuery.textScalerOf(context),
                  text: TextSpan(
                    style: TextStyle(
                      color: colors.inkSecondary,
                      fontSize: 14,
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.fontFamily,
                    ),
                    children: [
                      TextSpan(
                        text: user,
                        style: TextStyle(
                          color: colors.ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(text: ' $action '),
                      TextSpan(
                        text: target,
                        style: TextStyle(
                          color: colors.ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 4.h),
                AppText.body(time, color: colors.inkMuted, fontSize: 11.sp),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
