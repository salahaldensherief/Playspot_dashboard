import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/art_core/widgets/status_badge.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'booking_products_preview.dart';
import 'booking_refund_dialog.dart';
import 'session_financial_summary.dart';

class BookingDetailsFinancialSummary extends StatelessWidget {
  final Booking booking;

  const BookingDetailsFinancialSummary({super.key, required this.booking});

  Widget _buildBillRow(
    BuildContext context,
    String label,
    String value, {
    bool isTotal = false,
    Color? color,
  }) {
    final colors = PlaySpotColors.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isTotal ? colors.ink : colors.inkSecondary,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 13.sp : 12.sp,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color ?? colors.ink,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              fontSize: isTotal ? 15.sp : 12.sp,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    double extrasTotal = 0.0;
    for (final item in booking.extras) {
      final q = (item['quantity'] ?? item['qty'] ?? 1) as num;
      final p = (item['price'] ?? item['unit_price'] ?? 0.0) as num;
      extrasTotal += (q * p).toDouble();
    }
    if (extrasTotal == 0.0 &&
        booking.addonsPrice != null &&
        booking.addonsPrice! > 0) {
      extrasTotal = booking.addonsPrice!;
    }
    final roomBasePrice = (booking.totalPrice - extrasTotal).clamp(
      0.0,
      double.infinity,
    );
    final hasExtras = extrasTotal > 0 || booking.extras.isNotEmpty;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: colors.surfaceSunken,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText.subHeading(AppStrings.financialSummary, fontSize: 13.sp),
              switch (booking.paymentStatus) {
                PaymentStatus.paid => StatusBadge.success(AppStrings.paid),
                PaymentStatus.partial => StatusBadge.warning(AppStrings.partial),
                PaymentStatus.refunded => StatusBadge.danger(AppStrings.refunded),
                _ => StatusBadge.warning(AppStrings.unpaid),
              },
            ],
          ),
          SizedBox(height: 12.h),
          _buildBillRow(
            context,
            AppStrings.roomBasePrice,
            '${roomBasePrice.toStringAsFixed(0)} ${AppStrings.egp}',
          ),
          _buildBillRow(
            context,
            AppStrings.extrasTotal,
            '${extrasTotal.toStringAsFixed(0)} ${AppStrings.egp}',
            color: hasExtras ? colors.warning : null,
          ),
          if (booking.discountAmount != null && booking.discountAmount! > 0)
            _buildBillRow(
              context,
              AppStrings.discount,
              '-${booking.discountAmount!.toStringAsFixed(0)} ${AppStrings.egp}',
              color: colors.danger,
            ),
          Divider(color: colors.border),
          _buildBillRow(
            context,
            AppStrings.totalAmount,
            '${booking.totalPrice.toStringAsFixed(0)} ${AppStrings.egp}',
            isTotal: true,
            color: colors.success,
          ),
          _buildBillRow(
            context,
            'cashier.collected'.tr(),
            SessionFinancialSummary.formatCollected(booking),
          ),
          if (SessionFinancialSummary.formatRefunded(booking) != null)
            _buildBillRow(
              context,
              'refund_returned'.tr(),
              SessionFinancialSummary.formatRefunded(booking)!,
              color: colors.danger,
            ),
          _buildBillRow(
            context,
            'cashier.due'.tr(),
            SessionFinancialSummary.formatDue(booking),
          ),
          if (hasExtras) ...[
            SizedBox(height: 12.h),
            Divider(color: colors.border, height: 1),
            SizedBox(height: 10.h),
            BookingProductsPreview(booking: booking, maxVisibleItems: 10),
          ],
          BookingRefundButton(booking: booking),
        ],
      ),
    );
  }
}
