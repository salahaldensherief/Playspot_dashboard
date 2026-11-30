import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/booking_details_dialog.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/extend_session_dialog.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/room_occupancy_requests_badge.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/session_financial_summary.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_cubit.dart';

class RoomOccupancyActiveSection extends StatefulWidget {
  final Booking activeBooking;
  final RoomEntity room;

  const RoomOccupancyActiveSection({
    super.key,
    required this.activeBooking,
    required this.room,
  });

  @override
  State<RoomOccupancyActiveSection> createState() =>
      _RoomOccupancyActiveSectionState();
}

class _RoomOccupancyActiveSectionState
    extends State<RoomOccupancyActiveSection> {
  bool _isCompleting = false;

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final activeBooking = widget.activeBooking;
    final room = widget.room;
    final phone = activeBooking.userPhone;
    final isOpenTime = activeBooking.isOpenEnded;

    final colors = PlaySpotColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Customer Info Box
        Container(
          padding: EdgeInsets.all(10.r),
          decoration: BoxDecoration(
            color: colors.surfaceSunken,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.person, color: colors.accent, size: 14.r),
                      SizedBox(width: 6.w),
                      Flexible(
                        child: AppText.subHeading(
                          activeBooking.userName ?? AppStrings.anonymous,
                          fontSize: 13.sp,
                          color: colors.ink,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.w,
                      vertical: 2.h,
                    ),
                    decoration: BoxDecoration(
                      color: colors.infoSoft,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: AppText.body(
                      isOpenTime
                          ? 'cashier.awaitingFinal'.tr()
                          : '${'cashier.serverTotal'.tr()}: ${activeBooking.totalPrice.toStringAsFixed(2)} ${AppStrings.egp}',
                      fontSize: 11.sp,
                      color: colors.ink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 10,
                runSpacing: 4,
                children: [
                  for (final entry in [
                    MapEntry(
                      'cashier.collected'.tr(),
                      SessionFinancialSummary.formatCollected(activeBooking),
                    ),
                    MapEntry(
                      'cashier.due'.tr(),
                      SessionFinancialSummary.formatDue(activeBooking),
                    ),
                  ])
                    Text(
                      '${entry.key}: ${entry.value}',
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.inkSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
              if (phone != null && phone.isNotEmpty) ...[
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(Icons.phone, color: colors.accent, size: 12.r),
                    SizedBox(width: 6.w),
                    AppText.body(
                      phone,
                      fontSize: 11.sp,
                      color: colors.accent,
                    ),
                    SizedBox(width: 6.w),
                    InkWell(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: phone));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(AppStrings.phoneCopied),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Icon(
                        Icons.copy_rounded,
                        size: 12.r,
                        color: colors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: 10.h),

        RoomOccupancyRequestsBadge(booking: activeBooking, room: room),
        SizedBox(height: 10.h),

        // Action Buttons: Details & Extend
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton(
              text: AppStrings.bookingAndClientDetails,
              icon: Icons.info_outline_rounded,
              variant: AppButtonVariant.outlined,
              height: 44,
              onPressed: () {
                BookingDetailsDialog.show(context, booking: activeBooking);
              },
            ),
            const SizedBox(height: 8),
            AppButton(
              text: isOpenTime
                  ? AppStrings.completeAndCalculate
                  : AppStrings.extendTime,
              icon: isOpenTime
                  ? Icons.price_check_rounded
                  : Icons.add_alarm_rounded,
              variant: AppButtonVariant.primary,
              height: 44,
              isLoading: isOpenTime && _isCompleting,
              onPressed: (isOpenTime && _isCompleting)
                  ? null
                  : (isOpenTime
                        ? () => _completeOpenTimeSession(context)
                        : () =>
                              ExtendSessionDialog.show(context, activeBooking)),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _completeOpenTimeSession(BuildContext context) async {
    if (_isCompleting) return;
    setState(() => _isCompleting = true);

    try {
      final bookingCubit = context.read<BookingCubit>();
      final roomCubit = context.read<RoomCubit>();
      final result = await bookingCubit.completeOpenTimeSession(
        widget.activeBooking.id,
      );

      if (!context.mounted) return;

      if (result == null) {
        final message =
            bookingCubit.state.errorMessage ??
            AppStrings.failedToCompleteOpenTime;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: PlaySpotColors.of(context).danger,
          ),
        );
        return;
      }

      roomCubit.watchRooms(widget.activeBooking.loungeId, forceRefresh: true);
      final total = result['final_total'];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            total == null
                ? AppStrings.openTimeCompletedSuccess
                : '${AppStrings.openTimeCompletedSuccess}. ${AppStrings.totalPrice}: $total ${AppStrings.egp}',
          ),
          backgroundColor: PlaySpotColors.of(context).success,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isCompleting = false);
      }
    }
  }
}
