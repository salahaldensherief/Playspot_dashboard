import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/operations_tokens.dart';
import '../../../../art_core/theme/play_spot_theme.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../domain/entities/booking.dart';
import '../cubit/booking_cubit.dart';
import 'start_session_button.dart';
import 'manual_payment_verification_dialog.dart';
import 'session_live_clock.dart';

class CashierSessionTile extends StatelessWidget {
  final Booking booking;
  final bool selected;
  final VoidCallback onSelect;
  const CashierSessionTile({
    super.key,
    required this.booking,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    final paid = booking.paymentStatus == PaymentStatus.paid;
    return Semantics(
      selected: selected,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? colors.accentSoft : colors.surface,
          borderRadius: BorderRadius.circular(OperationsTokens.radius),
          border: Border.all(
            color: selected ? colors.accent : colors.border,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(OperationsTokens.radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onSelect,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    booking.roomName.isEmpty
                        ? AppStrings.roomLabel
                        : booking.roomName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.ink,
                      fontSize: OperationsTokens.valueFontSize,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    booking.userName ?? AppStrings.anonymous,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.inkSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _tag(
                        context,
                        paid ? AppStrings.paid : AppStrings.unpaid,
                        color: paid ? colors.success : colors.warning,
                        bgColor: paid ? colors.successSoft : colors.warningSoft,
                      ),
                      if (booking.isOpenEnded)
                        _tag(
                          context,
                          'cashier.open'.tr(),
                          color: colors.cyan,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  RepaintBoundary(child: SessionLiveClock(booking: booking)),
                  if (booking.status == BookingStatus.pendingVerification) ...[
                    const SizedBox(height: 8),
                    AppButton(
                      text: AppStrings.pendingVerification,
                      variant: AppButtonVariant.outlined,
                      foregroundColor: colors.warning,
                      icon: Icons.verified_user_rounded,
                      height: 48,
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) =>
                            ManualPaymentVerificationDialog(booking: booking),
                      ),
                    ),
                  ] else if (booking.canStartSession) ...[
                    const SizedBox(height: 8),
                    StartSessionButton(
                      bookingId: booking.id,
                      bookingDate: booking.date,
                      startTime: booking.startTime,
                      height: 48,
                    ),
                  ] else if (booking.status == BookingStatus.pending) ...[
                    const SizedBox(height: 8),
                    AppButton(
                      text: AppStrings.confirmBooking,
                      variant: AppButtonVariant.primary,
                      backgroundColor: colors.success,
                      foregroundColor: colors.onAccent,
                      icon: Icons.check_circle_outline_rounded,
                      height: 48,
                      onPressed: () => context
                          .read<BookingCubit>()
                          .approveBooking(booking.id),
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      text: AppStrings.reject,
                      height: 48,
                      variant: AppButtonVariant.outlined,
                      foregroundColor: colors.danger,
                      icon: Icons.cancel_outlined,
                      onPressed: () => context
                          .read<BookingCubit>()
                          .rejectBooking(booking.id),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tag(
    BuildContext context,
    String text, {
    Color? color,
    Color? bgColor,
  }) {
    final colors = PlaySpotColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor ??
            (color != null ? color.withValues(alpha: 0.12) : colors.surfaceSunken),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color != null
              ? color.withValues(alpha: 0.35)
              : colors.border,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color ?? colors.inkSecondary,
          fontWeight: color != null ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
