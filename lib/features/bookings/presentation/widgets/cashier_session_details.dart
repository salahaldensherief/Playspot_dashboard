import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../art_core/theme/operations_tokens.dart';
import '../../../../art_core/theme/play_spot_theme.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/widgets/operations_section.dart';
import '../../../requests/domain/entities/client_request_entity.dart';
import '../../domain/entities/booking.dart';
import 'booking_card_actions.dart';
import 'booking_details_dialog.dart';
import 'session_operations_summary.dart';
import 'session_financial_summary.dart';
import 'cashier_session_header.dart';
import 'session_customer_facts.dart';
import 'session_activity_facts.dart';
import 'session_workflow_progress.dart';

class CashierSessionDetails extends StatelessWidget {
  final SessionOperationsSummary summary;
  final List<ClientRequestEntity> requests;
  final VoidCallback? onManage;
  final bool showActions;
  const CashierSessionDetails({
    super.key,
    required this.summary,
    required this.requests,
    this.onManage,
    this.showActions = true,
  });
  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final booking = summary.booking;
    final customerNotes = <String>{
      for (final request in requests)
        if (request.metadata.notes?.trim().isNotEmpty == true)
          request.metadata.notes!.trim(),
      for (final order in booking.canteenOrders)
        if (order['note']?.toString().trim().isNotEmpty == true)
          order['note'].toString().trim(),
    };
    final colors = PlaySpotColors.of(context);
    final panelDecoration = BoxDecoration(
      color: colors.surface,
      borderRadius: BorderRadius.circular(OperationsTokens.radius),
      border: Border.all(color: colors.border),
    );
    final customer = _sectionCard(
      context,
      OperationsSection(
        title: 'cashier.sessionSection'.tr(),
        child: SessionCustomerFacts(booking: booking),
      ),
    );
    final bill = Container(
      decoration: BoxDecoration(
        color: colors.surfaceSunken,
        borderRadius: BorderRadius.circular(OperationsTokens.radius),
        border: Border.all(color: colors.border),
      ),
      padding: const EdgeInsets.all(OperationsTokens.padding),
      child: OperationsSection(
        title: 'cashier.paymentSection'.tr(),
        child: SessionFinancialSummary(booking: booking),
      ),
    );
    final activity = _sectionCard(
      context,
      OperationsSection(
        title: 'cashier.activitySection'.tr(),
        child: SessionActivityFacts(summary: summary, requests: requests),
      ),
    );
    return Container(
      decoration: panelDecoration,
      padding: const EdgeInsets.all(OperationsTokens.padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CashierSessionHeader(roomName: booking.roomName, onManage: onManage),
          const SizedBox(height: 16),
          if (customerNotes.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.warningSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: colors.warning.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.sticky_note_2_outlined,
                    size: 20,
                    color: colors.warning,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.notes,
                          style: TextStyle(
                            color: colors.warning,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        for (final note in customerNotes)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              note,
                              style: TextStyle(
                                color: colors.ink,
                                height: 1.4,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (booking.status == BookingStatus.upcoming ||
              booking.status == BookingStatus.inProgress ||
              booking.status == BookingStatus.completed) ...[
            SessionWorkflowProgress(booking: booking),
            const SizedBox(height: 16),
          ],
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 760) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: Column(
                        children: [
                          customer,
                          const SizedBox(height: 12),
                          activity,
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(flex: 4, child: bill),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  customer,
                  const SizedBox(height: 12),
                  bill,
                  const SizedBox(height: 12),
                  activity,
                ],
              );
            },
          ),
          if (showActions && booking.status != BookingStatus.inProgress) ...[
            const Divider(),
            BookingCardActions(
              booking: booking,
              isPaid: booking.paymentStatus == PaymentStatus.paid,
              isPending: booking.status == BookingStatus.pending,
              isCanStartSession: booking.status == BookingStatus.upcoming,
              onOpenDetails:
                  onManage ??
                  () => BookingDetailsDialog.show(context, booking: booking),
            ),
          ],
        ],
      ),
    );
  }

  Widget _sectionCard(BuildContext context, Widget child) {
    final colors = PlaySpotColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceSunken,
        borderRadius: BorderRadius.circular(OperationsTokens.radius),
        border: Border.all(color: colors.border),
      ),
      child: child,
    );
  }
}
