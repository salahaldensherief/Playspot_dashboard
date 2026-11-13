import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/live_indicator_badge.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_state.dart';

class BookingsCockpitStatsBar extends StatelessWidget {
  final String loungeId;
  final dynamic userLounge;
  final VoidCallback onNewBooking;
  final VoidCallback? onOpenRequests;

  const BookingsCockpitStatsBar({
    super.key,
    required this.loungeId,
    required this.userLounge,
    required this.onNewBooking,
    this.onOpenRequests,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocBuilder<BookingCubit, BookingState>(
      buildWhen: (prev, curr) =>
          prev.bookings != curr.bookings || prev.status != curr.status,
      builder: (context, bookingState) {
        return BlocBuilder<ShiftCubit, ShiftState>(
          buildWhen: (prev, curr) => prev.activeShift != curr.activeShift,
          builder: (context, shiftState) {
            final activeShift = shiftState.activeShift;
            final activeCount = bookingState.runningSessionCount;
            final pendingCount = bookingState.pendingBookings.length;
            final completedBookingValue = bookingState.currentShiftRevenue(
              activeShift: activeShift,
              userLounge: userLounge,
            );
            final metrics = [
              _Metric(label: AppStrings.activeSessions, value: '$activeCount'),
              _Metric(
                label: AppStrings.pendingRequests,
                value: '$pendingCount',
              ),
              _Metric(
                label: AppStrings.displayedCompletedBookingValue,
                value:
                    '${completedBookingValue.toStringAsFixed(0)} ${AppStrings.egp}',
              ),
            ];
            return LayoutBuilder(
              builder: (context, constraints) {
                final wide =
                    constraints.maxWidth >=
                    760 * MediaQuery.textScalerOf(context).scale(14) / 14;
                final newBooking = AppButton(
                  text: AppStrings.newBooking,
                  icon: Icons.add_rounded,
                  variant: AppButtonVariant.primary,
                  height: 44,
                  onPressed: onNewBooking,
                );
                return Material(
                  color: Theme.of(context).colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: wide
                        ? Row(
                            children: [
                              const LiveIndicatorBadge(),
                              const SizedBox(width: 24),
                              for (final metric in metrics)
                                Expanded(child: metric),
                              newBooking,
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Wrap(
                                spacing: 12,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const LiveIndicatorBadge(),
                                  if (onOpenRequests != null)
                                    IconButton(
                                      tooltip: AppStrings.pendingRequests,
                                      onPressed: onOpenRequests,
                                      icon: const Icon(
                                        Icons.notifications_active_outlined,
                                      ),
                                    ),
                                  newBooking,
                                ],
                              ),
                              const Divider(height: 24),
                              Wrap(
                                spacing: 24,
                                runSpacing: 12,
                                children: metrics,
                              ),
                            ],
                          ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
