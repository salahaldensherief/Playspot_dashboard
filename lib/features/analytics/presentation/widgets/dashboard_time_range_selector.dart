import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';

enum DashboardTimeRange { day, week, month }

class DashboardTimeRangeSelector extends StatelessWidget {
  final DashboardTimeRange selectedRange;
  final ValueChanged<DashboardTimeRange> onRangeChanged;

  const DashboardTimeRangeSelector({
    super.key,
    required this.selectedRange,
    required this.onRangeChanged,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: colors.border),
        boxShadow: colors.cardShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildRangeChip(colors, AppStrings.day, DashboardTimeRange.day),
          SizedBox(width: 4.w),
          _buildRangeChip(colors, AppStrings.week, DashboardTimeRange.week),
          SizedBox(width: 4.w),
          _buildRangeChip(colors, AppStrings.month, DashboardTimeRange.month),
        ],
      ),
    );
  }

  Widget _buildRangeChip(
    PlaySpotColors colors,
    String label,
    DashboardTimeRange range,
  ) {
    final bool isSelected = selectedRange == range;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        onTap: () => onRangeChanged(range),
        excludeFromSemantics: true,
        borderRadius: BorderRadius.circular(8.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: isSelected ? colors.accentSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: isSelected ? colors.accent : Colors.transparent,
            ),
          ),
          child: AppText.body(
            label,
            color: isSelected ? colors.accent : colors.inkSecondary,
            fontSize: 12.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
