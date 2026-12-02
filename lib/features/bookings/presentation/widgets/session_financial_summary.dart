import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../art_core/app_strings.dart';
import '../../domain/entities/booking.dart';
import 'session_fact.dart';
import '../../../../art_core/widgets/operations_facts_grid.dart';

class SessionFinancialSummary extends StatelessWidget {
  final Booking booking;
  final bool isLoadingAmounts;
  const SessionFinancialSummary({
    super.key,
    required this.booking,
    this.isLoadingAmounts = false,
  });

  static String formatCollected(Booking booking, {bool isLoading = false}) {
    if (isLoading) return '...';
    final collected = booking.confirmedCollectedAmount;
    if (collected == null) return 'cashier.unavailable'.tr();
    return '${collected.toStringAsFixed(2)} ${AppStrings.egp}';
  }

  static String formatDue(Booking booking, {bool isLoading = false}) {
    if (booking.isOpenEnded && booking.status == BookingStatus.inProgress) {
      return 'cashier.awaitingFinal'.tr();
    }
    if (isLoading) return '...';
    final due = booking.confirmedBalanceDueAmount;
    if (due == null) return 'cashier.unavailable'.tr();
    return '${due.toStringAsFixed(2)} ${AppStrings.egp}';
  }

  static String? formatRefunded(Booking booking) {
    final refunded = booking.confirmedRefundedAmount;
    if (refunded == null) return null;
    return '${refunded.toStringAsFixed(2)} ${AppStrings.egp}';
  }

  @override
  Widget build(BuildContext context) {
    final refundedText = formatRefunded(booking);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OperationsFactsGrid(
          children: [
            SessionFact(
              label: 'cashier.payment'.tr(),
              value: AppStrings.paymentStatusLabel(
                booking.paymentStatus.name.tr(),
              ),
            ),
            SessionFact(
              label: 'cashier.serverTotal'.tr(),
              value:
                  booking.isOpenEnded &&
                      booking.status == BookingStatus.inProgress
                  ? 'cashier.awaitingFinal'.tr()
                  : '${booking.totalPrice.toStringAsFixed(2)} ${AppStrings.egp}',
            ),
            SessionFact(
              label: 'cashier.collected'.tr(),
              value: formatCollected(booking, isLoading: isLoadingAmounts),
            ),
            if (refundedText != null)
              SessionFact(label: 'refund_returned'.tr(), value: refundedText),
            SessionFact(
              label: 'cashier.due'.tr(),
              value: formatDue(booking, isLoading: isLoadingAmounts),
            ),
          ],
        ),
        Text('cashier.financeNotice'.tr()),
      ],
    );
  }
}
