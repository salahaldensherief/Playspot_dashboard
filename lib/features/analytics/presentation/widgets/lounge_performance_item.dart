import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';

class LoungePerformanceItem extends StatelessWidget {
  final String name;
  final int bookings;
  final String revenue;
  final String trend;
  final String? countLabel;

  const LoungePerformanceItem({
    super.key,
    required this.name,
    required this.bookings,
    required this.revenue,
    required this.trend,
    this.countLabel,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    return Row(
      children: [
        Container(
          width: 40.r,
          height: 40.r,
          decoration: BoxDecoration(
            color: colors.surfaceSunken,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(Icons.business, color: colors.accent, size: 20.r),
        ),
        SizedBox(width: 16.w),
        Expanded(flex: 3, child: AppText.subHeading(name, fontSize: 14.sp)),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.body(
                countLabel ?? AppStrings.bookingsLabel,
                fontSize: 11.sp,
                color: colors.inkMuted,
              ),
              AppText.body('$bookings', fontSize: 13.sp),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.body(
                AppStrings.revenue,
                fontSize: 11.sp,
                color: colors.inkMuted,
              ),
              AppText.body(revenue, fontSize: 13.sp),
            ],
          ),
        ),
        if (trend.isNotEmpty)
          AppText.subHeading(trend, color: colors.success, fontSize: 13.sp),
      ],
    );
  }
}
