import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/core/di/di.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/customer_cancellation_summary.dart';
import 'package:play_spot_dashboard/features/bookings/domain/repositories/booking_repository.dart';
import 'package:play_spot_dashboard/features/users/presentation/cubit/moderation_cubit.dart';
import 'package:play_spot_dashboard/features/users/presentation/widgets/report_user_ban_dialog.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'customer_cancellation_history_dialog.dart';

class BookingDetailsCustomerCard extends StatefulWidget {
  final Booking booking;

  const BookingDetailsCustomerCard({super.key, required this.booking});

  @override
  State<BookingDetailsCustomerCard> createState() =>
      _BookingDetailsCustomerCardState();
}

class _BookingDetailsCustomerCardState
    extends State<BookingDetailsCustomerCard> {
  CustomerCancellationSummary? _summary;
  bool _isLoadingSummary = true;
  RealtimeChannel? _realtimeChannel;

  @override
  void initState() {
    super.initState();
    _fetchSummary();
    _subscribeRealtime();
  }

  @override
  void dispose() {
    if (_realtimeChannel != null) {
      Supabase.instance.client.removeChannel(_realtimeChannel!);
    }
    super.dispose();
  }

  Future<void> _fetchSummary() async {
    if (widget.booking.loungeId.isEmpty || widget.booking.userId.isEmpty) {
      if (mounted) setState(() => _isLoadingSummary = false);
      return;
    }

    try {
      final repository = sl<BookingRepository>();
      final result = await repository.getBookingCancellationSummary(
        loungeId: widget.booking.loungeId,
        userId: widget.booking.userId,
      );

      result.fold(
        (_) {
          if (mounted) setState(() => _isLoadingSummary = false);
        },
        (summaryData) {
          if (mounted) {
            setState(() {
              _summary = summaryData;
              _isLoadingSummary = false;
            });
          }
        },
      );
    } catch (_) {
      if (mounted) setState(() => _isLoadingSummary = false);
    }
  }

  void _subscribeRealtime() {
    if (widget.booking.loungeId.isEmpty) return;
    try {
      final channelName =
          'public:bookings_cancellation_${widget.booking.loungeId}_${widget.booking.userId}';
      _realtimeChannel = Supabase.instance.client.channel(channelName);
      _realtimeChannel!
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'bookings',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'lounge_id',
              value: widget.booking.loungeId,
            ),
            callback: (payload) {
              final newStatus = payload.newRecord['status']?.toString();
              if (newStatus == 'cancelled' ||
                  payload.eventType == PostgresChangeEvent.update) {
                _fetchSummary();
              }
            },
          )
          .subscribe();
    } catch (_) {}
  }

  void _showWarningIssueDialog(BuildContext context) {
    final colors = PlaySpotColors.of(context);
    showDialog(
      context: context,
      builder: (diagContext) => AlertDialog(
        backgroundColor: colors.surface,
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: colors.warning),
            SizedBox(width: 8.w),
            Text(
              AppStrings.issueWarningBtn,
              style: TextStyle(color: colors.ink),
            ),
          ],
        ),
        content: Text(
          'customer_warning_not_connected'.tr(),
          style: TextStyle(color: colors.inkSecondary),
        ),
        actions: [
          AppButton(
            text: AppStrings.cancel,
            variant: AppButtonVariant.text,
            onPressed: () => Navigator.pop(diagContext),
          ),
        ],
      ),
    );
  }

  void _openBanReportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider(
        create: (_) => sl<ModerationCubit>(),
        child: ReportUserBanDialog(
          loungeId: widget.booking.loungeId,
          userId: widget.booking.userId,
          bookingId: widget.booking.id,
          userName: widget.booking.userName,
        ),
      ),
    );
  }

  void _openHistoryDialog(BuildContext context) {
    if (_summary == null) return;
    showDialog(
      context: context,
      builder: (_) => CustomerCancellationHistoryDialog(
        userName: widget.booking.userName ?? AppStrings.anonymous,
        history: _summary!.history,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final booking = widget.booking;
    final currentUser = context.watch<LoginCubit>().state.user;
    final isLoungeAdmin = currentUser?.isLoungeAdmin == true;

    final afterApprovalCount = _summary?.afterApprovalCount ?? 0;
    final last90DaysCount = _summary?.last90DaysCount ?? 0;
    final bool hasCancellationAlert = afterApprovalCount >= 1;

    final colors = PlaySpotColors.of(context);
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: colors.surfaceSunken,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22.r,
                backgroundColor: colors.accentSoft,
                child: Text(
                  (booking.userName ?? 'C').substring(0, 1).toUpperCase(),
                  style: TextStyle(
                    color: colors.accent,
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.userName ?? AppStrings.anonymous,
                      style: TextStyle(
                        color: colors.ink,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      booking.userPhone ?? 'no_customer_phone'.tr(),
                      style: TextStyle(
                        color: colors.inkSecondary,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              if (isLoungeAdmin)
                IconButton(
                  icon: Icon(
                    Icons.report_problem_outlined,
                    color: colors.danger,
                    size: 20,
                  ),
                  tooltip: AppStrings.reportCustomerTooltip,
                  onPressed: () => _openBanReportDialog(context),
                ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: booking.isFirstBooking
                      ? colors.warning.withValues(alpha: 0.14)
                      : colors.surface,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: booking.isFirstBooking
                        ? colors.warning.withValues(alpha: 0.45)
                        : colors.border,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      booking.isFirstBooking
                          ? Icons.star_rounded
                          : Icons.person_pin_circle_outlined,
                      size: 14.r,
                      color: booking.isFirstBooking
                          ? colors.warning
                          : colors.purple,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      booking.isFirstBooking
                          ? AppStrings.firstBookingBadge
                          : AppStrings.returningCustomerBadge,
                      style: TextStyle(
                        color: booking.isFirstBooking
                            ? colors.warning
                            : colors.ink,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Cancellation summary section
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: hasCancellationAlert
                    ? colors.warning.withValues(alpha: 0.45)
                    : colors.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.event_busy_rounded,
                          size: 16.r,
                          color: hasCancellationAlert
                              ? colors.warning
                              : colors.inkMuted,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          AppStrings.cancellationSummary,
                          style: TextStyle(
                            color: colors.ink,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    if (_summary != null && _summary!.history.isNotEmpty)
                      InkWell(
                        onTap: () => _openHistoryDialog(context),
                        child: Text(
                          AppStrings.viewCancellationHistory,
                          style: TextStyle(
                            color: colors.accent,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 6.h),
                if (_isLoadingSummary)
                  SizedBox(
                    height: 20.h,
                    child: Row(
                      children: [
                        SizedBox(
                          width: 12.r,
                          height: 12.r,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.accent,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'loading_cancellation_history'.tr(),
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Wrap(
                    spacing: 12.w,
                    runSpacing: 4.h,
                    children: [
                      Text(
                        '${AppStrings.afterApprovalCountLabel}: $afterApprovalCount',
                        style: TextStyle(
                          color: afterApprovalCount > 0
                              ? colors.warning
                              : colors.inkSecondary,
                          fontSize: 11.sp,
                          fontWeight: afterApprovalCount > 0
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      Text(
                        '${AppStrings.last90DaysCountLabel}: $last90DaysCount',
                        style: TextStyle(
                          color: colors.inkSecondary,
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                  ),

                // Threshold Alert Banner & Action Buttons for Manager / Owner
                if (hasCancellationAlert) ...[
                  SizedBox(height: 8.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(8.r),
                    decoration: BoxDecoration(
                      color: colors.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6.r),
                      border: Border.all(
                        color: colors.warning.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.cancellationThresholdWarning,
                          style: TextStyle(
                            color: colors.warning,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (isLoungeAdmin) ...[
                          SizedBox(height: 6.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              AppButton(
                                text: AppStrings.issueWarningBtn,
                                icon: Icons.warning_amber_rounded,
                                variant: AppButtonVariant.outlined,
                                foregroundColor: colors.warning,
                                height: 32.h,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                fontSize: 11.sp,
                                onPressed: () =>
                                    _showWarningIssueDialog(context),
                              ),
                              SizedBox(width: 8.w),
                              AppButton(
                                text: AppStrings.requestBanBtn,
                                icon: Icons.gavel_rounded,
                                variant: AppButtonVariant.danger,
                                height: 32.h,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                fontSize: 11.sp,
                                onPressed: () => _openBanReportDialog(context),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
