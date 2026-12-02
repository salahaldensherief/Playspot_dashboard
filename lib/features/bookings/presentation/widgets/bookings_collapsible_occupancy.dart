import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/room_occupancy_grid.dart';

class BookingsCollapsibleOccupancy extends StatefulWidget {
  final String loungeId;
  final bool initialExpanded;

  const BookingsCollapsibleOccupancy({
    super.key,
    required this.loungeId,
    this.initialExpanded = true,
  });

  @override
  State<BookingsCollapsibleOccupancy> createState() =>
      _BookingsCollapsibleOccupancyState();
}

class _BookingsCollapsibleOccupancyState
    extends State<BookingsCollapsibleOccupancy> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initialExpanded;
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: colors.isDark ? 0.12 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(16.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(6.r),
                        decoration: BoxDecoration(
                          color: colors.purpleSoft,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Icon(
                          Icons.dashboard_customize_outlined,
                          color: colors.purple,
                          size: 18,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      AppText.subHeading(
                        AppStrings.devicesAndRoomsMap,
                        fontSize: 14.sp,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: colors.infoSoft,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          _isExpanded
                              ? 'hide_occupancy_map'.tr()
                              : 'show_occupancy_map'.tr(),
                          style: TextStyle(
                            color: colors.accent,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Icon(
                        _isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: colors.inkSecondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            Divider(color: colors.border, height: 1),
            Padding(
              padding: EdgeInsets.all(14.r),
              child: RoomOccupancyGrid(loungeId: widget.loungeId),
            ),
          ],
        ],
      ),
    );
  }
}
