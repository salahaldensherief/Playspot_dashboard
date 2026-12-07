import 'dashboard_kpi_layout.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/shimmer_loading.dart';
import 'package:play_spot_dashboard/art_core/widgets/stat_card.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:play_spot_dashboard/features/requests/presentation/client_requests_cubit.dart';
import '../dashboard_cubit.dart';
import '../dashboard_state.dart';
import '../lounge_stats_cubit.dart';
import '../lounge_stats_state.dart';
import '../lounge_kpi_snapshot.dart';

class CockpitKpiGrid extends StatelessWidget {
  final bool isSuperAdmin;
  final VoidCallback? onRetry;

  const CockpitKpiGrid({super.key, this.isSuperAdmin = false, this.onRetry});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    if (isSuperAdmin) {
      return _SuperAdminKpiGrid(onRetry: onRetry);
    }
    return _LoungeOwnerKpiGrid(onRetry: onRetry);
  }
}

class _SuperAdminKpiGrid extends StatelessWidget {
  final VoidCallback? onRetry;

  const _SuperAdminKpiGrid({this.onRetry});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocBuilder<DashboardCubit, DashboardState>(
      buildWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.totalRevenue != curr.totalRevenue ||
          prev.activeSessions != curr.activeSessions ||
          prev.occupancyRate != curr.occupancyRate ||
          prev.totalLounges != curr.totalLounges ||
          prev.totalUsers != curr.totalUsers ||
          prev.totalBookings != curr.totalBookings ||
          prev.bookingsToday != curr.bookingsToday ||
          prev.cancelledBookings != curr.cancelledBookings,
      builder: (context, state) {
        if (state.status == FeatureStatus.loading) {
          return const _KpiGridShimmer(itemCount: 4);
        }

        if (state.status == FeatureStatus.failure) {
          return _KpiErrorCard(
            message: AppStrings.failedToLoadStats,
            onRetry: onRetry,
          );
        }

        final colors = PlaySpotColors.of(context);
        return DashboardKpiLayout(
          children: [
            StatCard(
              title: 'platform_lounges_count'.tr(),
              value: '${state.totalLounges}',
              icon: Icons.storefront_outlined,
              iconColor: colors.purple,
            ),
            StatCard(
              title: 'platform_users_count'.tr(),
              value: '${state.totalUsers}',
              icon: Icons.people_outline,
              iconColor: colors.accent,
            ),
            StatCard(
              title: AppStrings.bookingsLabel,
              value: '${state.totalBookings}',
              icon: Icons.confirmation_number_outlined,
              iconColor: colors.cyan,
            ),
            StatCard(
              title: 'non_cancelled_booking_value'.tr(),
              value:
                  '${state.totalRevenue.toStringAsFixed(0)} ${AppStrings.egp}',
              subtitle: 'booking_value_not_collected_cash'.tr(),
              icon: Icons.receipt_long_outlined,
              iconColor: colors.success,
            ),
          ],
        );
      },
    );
  }
}

class _LoungeOwnerKpiGrid extends StatelessWidget {
  final VoidCallback? onRetry;

  const _LoungeOwnerKpiGrid({this.onRetry});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocBuilder<LoungeStatsCubit, LoungeStatsState>(
      buildWhen: (prev, curr) =>
          prev.status != curr.status || prev.stats != curr.stats,
      builder: (context, loungeStatsState) {
        return BlocBuilder<BookingCubit, BookingState>(
          buildWhen: (prev, curr) =>
              prev.status != curr.status || prev.bookings != curr.bookings,
          builder: (context, bookingState) {
            return BlocBuilder<DashboardCubit, DashboardState>(
              buildWhen: (prev, curr) =>
                  prev.activeSessionsList != curr.activeSessionsList,
              builder: (context, dashState) {
                if (loungeStatsState.status == LoungeStatsStatus.loading &&
                    loungeStatsState.stats == null) {
                  return const _KpiGridShimmer(itemCount: 6);
                }

                if (loungeStatsState.status == LoungeStatsStatus.failure &&
                    loungeStatsState.stats == null) {
                  return _KpiErrorCard(
                    message:
                        loungeStatsState.errorMessage ??
                        AppStrings.failedToLoadStats,
                    onRetry: onRetry,
                  );
                }

                final stats = loungeStatsState.stats;
                final bookings = bookingState.bookings;
                final isCashier = context.select(
                  (LoginCubit cubit) => cubit.state.user?.isCashier ?? false,
                );
                final requests = context.select(
                  (ClientRequestsCubit cubit) => cubit.state.requests,
                );
                final metrics = LoungeKpiSnapshot.fromData(
                  stats: stats,
                  bookings: bookings,
                  liveSessions: dashState.activeSessionsList,
                  hasLiveSessionsSnapshot: dashState.activeSessionsStats
                      .containsKey('active_count'),
                  requests: requests,
                  fallbackOccupancyRate: dashState.occupancyRate,
                );
                final todayRevenue = metrics.todayRevenue;
                final occupancyRate = metrics.occupancyRate;
                final occupiedRooms = metrics.occupiedRooms;
                final totalRooms = metrics.totalRooms;
                final activeCount = metrics.activeSessionsCount;
                final endingSoonCount = metrics.endingSoonCount;
                final pendingProofsCount = metrics.pendingProofsCount;
                final unattendedRequestsCount = metrics.unattendedRequestsCount;
                final cancellationsCount = metrics.cancellationsCount;

                final colors = PlaySpotColors.of(context);
                return DashboardKpiLayout(
                  children: isCashier
                      ? [
                          // 1. Active Bookings / Sessions
                          StatCard(
                            title: AppStrings.activeSessions,
                            value: '$activeCount',
                            subtitle: AppStrings.openSessionsCount(activeCount),
                            trendValue: 0.0,
                            icon: Icons.sports_esports_outlined,
                            iconColor: colors.accent,
                          ),

                          // 2. Ending Soon
                          StatCard(
                            title: AppStrings.sessionsEndingSoon,
                            value: '$endingSoonCount',
                            subtitle: endingSoonCount > 0
                                ? AppStrings.sessionsNeedAttention
                                : AppStrings.systemHealth,
                            trendValue: 0.0,
                            icon: Icons.alarm_on_rounded,
                            iconColor: endingSoonCount > 0
                                ? colors.warning
                                : colors.cyan,
                          ),

                          // 3. Room Occupancy
                          StatCard(
                            title: AppStrings.loungeOccupancy,
                            value: totalRooms > 0
                                ? '$occupiedRooms / $totalRooms'
                                : '0',
                            valueTextDirection: TextDirection.ltr,
                            subtitle: totalRooms > 0
                                ? AppStrings.occupiedRoomsSubtitle(
                                    occupiedRooms,
                                    totalRooms,
                                  )
                                : AppStrings.rooms,
                            trendValue: 0.0,
                            icon: Icons.meeting_room_outlined,
                            iconColor: colors.purple,
                          ),

                          // 4. Pending Payment Proofs
                          StatCard(
                            title: AppStrings.pendingPaymentProofs,
                            value: '$pendingProofsCount',
                            subtitle: pendingProofsCount > 0
                                ? AppStrings.pendingRequests
                                : AppStrings.systemHealth,
                            trendValue: 0.0,
                            icon: Icons.receipt_long_outlined,
                            iconColor: pendingProofsCount > 0
                                ? colors.warning
                                : colors.inkMuted,
                          ),

                          // 5. Unattended Client Requests
                          StatCard(
                            title: AppStrings.sessionRequests,
                            value: '$unattendedRequestsCount',
                            subtitle: unattendedRequestsCount > 0
                                ? AppStrings.needsAttention
                                : AppStrings.systemHealth,
                            trendValue: 0.0,
                            icon: Icons.notifications_active_outlined,
                            iconColor: unattendedRequestsCount > 0
                                ? colors.danger
                                : colors.inkMuted,
                          ),

                          // 6. No-Shows / Cancellations
                          StatCard(
                            title: AppStrings.noShowsAndCancellations,
                            value: '$cancellationsCount',
                            subtitle: cancellationsCount > 0
                                ? AppStrings.cancelled
                                : AppStrings.systemHealth,
                            trendValue: 0.0,
                            icon: Icons.event_busy_outlined,
                            iconColor: cancellationsCount > 0
                                ? colors.danger
                                : colors.inkMuted,
                          ),
                        ]
                      : [
                          // 1. Today Revenue
                          StatCard(
                            title: AppStrings.dailyRevenue,
                            value:
                                '${todayRevenue.toStringAsFixed(0)} ${AppStrings.egp}',
                            subtitle: AppStrings.dailyTotal,
                            trendValue: 0.0,
                            icon: Icons.payments_outlined,
                            iconColor: colors.success,
                          ),

                          // 2. Room Occupancy
                          StatCard(
                            title: AppStrings.loungeOccupancy,
                            value:
                                '${(occupancyRate * 100).toStringAsFixed(0)}%',
                            subtitle: totalRooms > 0
                                ? AppStrings.occupiedRoomsSubtitle(
                                    occupiedRooms,
                                    totalRooms,
                                  )
                                : AppStrings.rooms,
                            trendValue: 0.0,
                            icon: Icons.meeting_room_outlined,
                            iconColor: colors.purple,
                          ),

                          // 3. Active Bookings / Sessions
                          StatCard(
                            title: AppStrings.activeSessions,
                            value: '$activeCount',
                            subtitle: AppStrings.openSessionsCount(activeCount),
                            trendValue: 0.0,
                            icon: Icons.sports_esports_outlined,
                            iconColor: colors.accent,
                          ),

                          // 4. Pending Payment Proofs
                          StatCard(
                            title: AppStrings.pendingPaymentProofs,
                            value: '$pendingProofsCount',
                            subtitle: pendingProofsCount > 0
                                ? AppStrings.pendingRequests
                                : AppStrings.systemHealth,
                            trendValue: 0.0,
                            icon: Icons.receipt_long_outlined,
                            iconColor: pendingProofsCount > 0
                                ? colors.warning
                                : colors.inkMuted,
                          ),

                          // 5. No-Shows / Cancellations
                          StatCard(
                            title: AppStrings.noShowsAndCancellations,
                            value: '$cancellationsCount',
                            subtitle: cancellationsCount > 0
                                ? AppStrings.cancelled
                                : AppStrings.systemHealth,
                            trendValue: 0.0,
                            icon: Icons.event_busy_outlined,
                            iconColor: cancellationsCount > 0
                                ? colors.danger
                                : colors.inkMuted,
                          ),

                          // 6. Unattended Client Requests
                          StatCard(
                            title: AppStrings.sessionRequests,
                            value: '$unattendedRequestsCount',
                            subtitle: unattendedRequestsCount > 0
                                ? AppStrings.needsAttention
                                : AppStrings.systemHealth,
                            trendValue: 0.0,
                            icon: Icons.notifications_active_outlined,
                            iconColor: unattendedRequestsCount > 0
                                ? colors.danger
                                : colors.inkMuted,
                          ),
                        ],
                );
              },
            );
          },
        );
      },
    );
  }
}

class _KpiGridShimmer extends StatelessWidget {
  const _KpiGridShimmer({required this.itemCount});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return DashboardKpiLayout(
      children: [
        for (var index = 0; index < itemCount; index++)
          ShimmerLoading.rounded(height: 128 * scale),
      ],
    );
  }
}

class _KpiErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const _KpiErrorCard({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.danger.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: colors.danger,
            size: 28.r,
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: colors.ink,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (onRetry != null) ...[
            SizedBox(width: 12.w),
            AppButton(
              text: AppStrings.retry,
              icon: Icons.refresh,
              variant: AppButtonVariant.outlined,
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }
}
