import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/play_spot_theme.dart';
import '../../../../art_core/widgets/app_text.dart';

class LiveFeedHeader extends StatelessWidget {
  final int activeCount;
  final bool isLoading;

  const LiveFeedHeader({
    super.key,
    required this.activeCount,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 12.r,
                height: 12.r,
                decoration: BoxDecoration(
                  color: colors.success,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 12.w),
              Flexible(
                child: AppText.heading(
                  AppStrings.activeSessions,
                  fontSize: 18.sp,
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: colors.infoSoft,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: AppText.body(
                  '$activeCount',
                  color: colors.accent,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        if (isLoading)
          SizedBox(
            width: 16.r,
            height: 16.r,
            child: const CircularProgressIndicator(strokeWidth: 2),
          ),
      ],
    );
  }
}
