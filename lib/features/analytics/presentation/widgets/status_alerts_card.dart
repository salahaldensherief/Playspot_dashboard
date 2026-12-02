import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'alert_item.dart';

class StatusAlertsCard extends StatelessWidget {
  final int openShifts;
  final int lowStock;

  const StatusAlertsCard({
    super.key,
    required this.openShifts,
    required this.lowStock,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.border),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.systemHealth,
              style: TextStyle(
                color: colors.inkSecondary,
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8.h),
            AlertItem(
              icon: Icons.access_time_filled_outlined,
              label: AppStrings.shiftActive,
              value: openShifts.toString(),
              color: openShifts > 0 ? colors.success : colors.warning,
            ),
            SizedBox(height: 6.h),
            AlertItem(
              icon: Icons.inventory_2_outlined,
              label: AppStrings.lowStock,
              value: lowStock.toString(),
              color: lowStock > 0 ? colors.danger : colors.success,
            ),
          ],
        ),
      ),
    );
  }
}
