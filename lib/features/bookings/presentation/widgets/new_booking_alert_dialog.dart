import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import '../../domain/entities/booking.dart';
import '../cubit/booking_cubit.dart';
import 'booking_products_preview.dart';

class NewBookingAlertDialog extends StatelessWidget {
  final Booking booking;

  const NewBookingAlertDialog({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final screenSize = MediaQuery.sizeOf(context);
    final double extrasTotal = booking.addonsPrice ?? 0.0;
    final double roomPrice =
        booking.roomPrice ??
        (booking.totalPrice - extrasTotal).clamp(0.0, double.infinity);
    final bool hasExtras =
        extrasTotal > 0 ||
        booking.extras.isNotEmpty ||
        booking.canteenOrders.isNotEmpty;

    final colors = PlaySpotColors.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        width: math.min(440.w, screenSize.width - 32),
        constraints: BoxConstraints(maxHeight: screenSize.height * 0.9),
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: colors.accent, width: 2),
          boxShadow: [
            BoxShadow(
              color: colors.accent.withValues(alpha: 0.22),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Banner
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: colors.accentSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_active_rounded,
                    color: colors.accent,
                    size: 28.r,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.newBookingArrived,
                        style: TextStyle(
                          color: colors.ink,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        AppStrings.realtimeBookingAlert,
                        style: TextStyle(
                          color: colors.inkSecondary,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),

            // Details Container
            Flexible(
              child: Scrollbar(
                thumbVisibility: true,
                child: SingleChildScrollView(
                  child: Container(
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: colors.surfaceSunken,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: colors.border),
                    ),
                    child: Column(
                      children: [
                        _buildDetailRow(
                          colors: colors,
                          icon: Icons.person_outline_rounded,
                          label: AppStrings.userLabel,
                          value: booking.userName ?? AppStrings.guestClient,
                        ),
                        SizedBox(height: 8.h),
                        _buildDetailRow(
                          colors: colors,
                          icon: Icons.meeting_room_outlined,
                          label: AppStrings.roomLabel,
                          value: booking.roomName,
                        ),
                        SizedBox(height: 8.h),
                        _buildDetailRow(
                          colors: colors,
                          icon: Icons.access_time_rounded,
                          label: AppStrings.schedule,
                          value: booking.startTime,
                        ),
                        if (hasExtras) ...[
                          SizedBox(height: 8.h),
                          _buildDetailRow(
                            colors: colors,
                            icon: Icons.tv_rounded,
                            label: AppStrings.basePrice,
                            value:
                                '${roomPrice.toStringAsFixed(0)} ${AppStrings.egp}',
                            valueColor: colors.inkSecondary,
                          ),
                          SizedBox(height: 8.h),
                          _buildDetailRow(
                            colors: colors,
                            icon: Icons.extension_outlined,
                            label: AppStrings.additionalItems,
                            value:
                                '+${extrasTotal.toStringAsFixed(0)} ${AppStrings.egp}',
                            valueColor: colors.warning,
                          ),
                        ],
                        SizedBox(height: 8.h),
                        _buildDetailRow(
                          colors: colors,
                          icon: Icons.payments_outlined,
                          label: AppStrings.totalPriceLabel,
                          value:
                              '${booking.totalPrice.toStringAsFixed(0)} ${AppStrings.egp}',
                          valueColor: colors.success,
                        ),
                        if (hasExtras) ...[
                          SizedBox(height: 10.h),
                          Divider(
                            color: colors.border,
                            height: 1,
                          ),
                          SizedBox(height: 8.h),
                          BookingProductsPreview(
                            booking: booking,
                            maxVisibleItems: 6,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20.h),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: AppStrings.close,
                    variant: AppButtonVariant.outlined,
                    height: 44.h,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: AppButton(
                    text: AppStrings.confirmBooking,
                    variant: AppButtonVariant.primary,
                    backgroundColor: colors.success,
                    icon: Icons.check_circle_rounded,
                    height: 44.h,
                    onPressed: () {
                      context.read<BookingCubit>().approveBooking(booking.id);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required PlaySpotColors colors,
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 16.r, color: colors.inkSecondary),
            SizedBox(width: 6.w),
            AppText.body(
              label,
              fontSize: 12.sp,
              color: colors.inkSecondary,
            ),
          ],
        ),
        AppText.subHeading(
          value,
          fontSize: 13.sp,
          color: valueColor ?? colors.ink,
        ),
      ],
    );
  }
}
