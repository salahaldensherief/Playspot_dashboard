import 'package:easy_localization/easy_localization.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import '../../../../../art_core/widgets/app_avatar.dart';
import '../shift_cubit.dart';
import '../shift_state.dart';
import '../../../domain/entities/live_shift_overview_entity.dart';
import 'close_shift_dialog.dart';
import 'shift_handover_summary_dialog.dart';

class AdminShiftMonitoringBar extends StatefulWidget {
  const AdminShiftMonitoringBar({super.key});

  @override
  State<AdminShiftMonitoringBar> createState() =>
      _AdminShiftMonitoringBarState();
}

class _AdminShiftMonitoringBarState extends State<AdminShiftMonitoringBar> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _refreshOverview();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) setState(() {});
    });
  }

  void _refreshOverview() {
    final user = context.read<LoginCubit>().state.user;
    if (user?.loungeId != null) {
      context.read<ShiftCubit>().getLiveShiftOverview(user!.loungeId!);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _getElapsedTime(DateTime? startTime) {
    if (startTime == null) return '--';
    final diff = DateTime.now().difference(startTime);
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    return '${hours}h ${minutes}m ago';
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocBuilder<ShiftCubit, ShiftState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.liveOverview != current.liveOverview,
      builder: (context, state) {
        final colors = PlaySpotColors.of(context);
        if (state.status == ShiftStatus.loading && state.liveOverview == null) {
          return LinearProgressIndicator(
            color: colors.accent,
            backgroundColor: Colors.transparent,
          );
        }

        if (state.status == ShiftStatus.error) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'shift_overview_unavailable'.tr(),
              style: TextStyle(color: colors.warning),
            ),
          );
        }
        final overview = state.liveOverview;
        if (overview == null || !overview.hasActiveShift) {
          return _buildNoActiveShiftWarning(context);
        }

        return _buildMonitoringBanner(context, overview);
      },
    );
  }

  Widget _buildNoActiveShiftWarning(BuildContext context) {
    final colors = PlaySpotColors.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: colors.dangerSoft,
        border: Border(
          bottom: BorderSide(color: colors.danger.withValues(alpha: 0.25)),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: colors.danger,
            size: 20.r,
          ),
          SizedBox(width: 12.w),
          AppText.body(
            'no_active_shift_running'.tr(),
            color: colors.danger,
            fontWeight: FontWeight.bold,
          ),
          const Spacer(),
          AppButton(
            text: 'open_shift_now'.tr(),
            icon: Icons.flash_on_rounded,
            variant: AppButtonVariant.primary,
            backgroundColor: colors.success,
            foregroundColor: colors.onAccent,
            height: 32.h,
            onPressed: () async {
              final user = context.read<LoginCubit>().state.user;
              if (user?.loungeId != null) {
                final success = await context.read<ShiftCubit>().quickOpenShift(
                  user!.loungeId!,
                  0.0,
                );
                if (context.mounted && success) {
                  _refreshOverview();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: colors.onAccent,
                          ),
                          const SizedBox(width: 8),
                          Text(AppStrings.shiftOpenedSuccess),
                        ],
                      ),
                      backgroundColor: colors.success,
                    ),
                  );
                }
              }
            },
          ),
          SizedBox(width: 8.w),
          IconButton(
            icon: Icon(Icons.refresh, color: colors.danger, size: 20.r),
            onPressed: _refreshOverview,
          ),
        ],
      ),
    );
  }

  Widget _buildMonitoringBanner(
    BuildContext context,
    LiveShiftOverviewEntity overview,
  ) {
    final startTime = overview.startTime;
    final startTimeStr = startTime != null
        ? DateFormat.jm().format(startTime)
        : '--:--';
    final elapsed = _getElapsedTime(startTime);
    final bool isMobile = MediaQuery.sizeOf(context).width < 850;

    if (isMobile) {
      return _buildMobileMonitoringBanner(
        context,
        overview,
        startTimeStr,
        elapsed,
      );
    }

    final colors = PlaySpotColors.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: colors.isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Cashier Profile
          Builder(
            builder: (context) {
              return AppAvatar(
                radius: 24.r,
                imageUrl: overview.cashierAvatar,
                backgroundColor: colors.infoSoft,
                fallback: Icon(
                  Icons.person,
                  color: colors.accent,
                  size: 24.r,
                ),
              );
            },
          ),
          SizedBox(width: 16.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.body(
                overview.cashierName ?? 'Cashier',
                fontWeight: FontWeight.bold,
              ),
              AppText.body(
                overview.cashierPhone ?? '',
                color: colors.inkSecondary,
                fontSize: 12.sp,
              ),
            ],
          ),

          VerticalDivider(width: 40.w, color: colors.border),

          // Time Info
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.body(
                "Started at $startTimeStr",
                color: colors.inkSecondary,
                fontSize: 12.sp,
              ),
              Row(
                children: [
                  Icon(
                    Icons.timer_outlined,
                    color: colors.accent,
                    size: 14.r,
                  ),
                  SizedBox(width: 4.w),
                  AppText.body(
                    elapsed,
                    fontWeight: FontWeight.bold,
                    color: colors.accent,
                  ),
                ],
              ),
            ],
          ),

          const Spacer(),

          // Stats
          _buildStatItem(
            context,
            "Cash",
            "${overview.cashInDrawer?.toStringAsFixed(0) ?? '—'} ${AppStrings.egp}",
          ),
          SizedBox(width: 24.w),
          _buildStatItem(
            context,
            "Digital",
            "${overview.digitalPayments?.toStringAsFixed(0) ?? '—'} ${AppStrings.egp}",
          ),
          SizedBox(width: 24.w),
          _buildStatItem(
            context,
            "Sessions",
            overview.activeSessions?.toString() ?? '—',
            icon: Icons.videogame_asset_outlined,
          ),

          SizedBox(width: 40.w),

          // Action
          AppButton(
            text: "Force Close",
            variant: AppButtonVariant.danger,
            icon: Icons.power_settings_new_rounded,
            height: 36.h,
            onPressed: () => _confirmForceClose(context, overview),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileMonitoringBanner(
    BuildContext context,
    LiveShiftOverviewEntity overview,
    String startTime,
    String elapsed,
  ) {
    final colors = PlaySpotColors.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Builder(
                builder: (context) {
                  return AppAvatar(
                    radius: 20.r,
                    imageUrl: overview.cashierAvatar,
                    fallback: Icon(Icons.person, size: 20.r),
                  );
                },
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.body(
                      overview.cashierName ?? 'Staff',
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                    ),
                    AppText.body(
                      "Since $startTime ($elapsed)",
                      color: colors.inkSecondary,
                      fontSize: 11.sp,
                    ),
                  ],
                ),
              ),
              AppButton(
                text: "Close",
                variant: AppButtonVariant.danger,
                height: 30.h,
                onPressed: () => _confirmForceClose(context, overview),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem(
                context,
                "Cash",
                overview.cashInDrawer?.toStringAsFixed(0) ?? '—',
              ),
              _buildStatItem(
                context,
                "Digital",
                overview.digitalPayments?.toStringAsFixed(0) ?? '—',
              ),
              _buildStatItem(
                context,
                "Active",
                overview.activeSessions?.toString() ?? '—',
                icon: Icons.videogame_asset_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value, {
    IconData? icon,
  }) {
    final colors = PlaySpotColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.body(label, color: colors.inkSecondary, fontSize: 10.sp),
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14.r, color: colors.ink),
              SizedBox(width: 4.w),
            ],
            AppText.body(value, fontWeight: FontWeight.bold),
          ],
        ),
      ],
    );
  }

  void _confirmForceClose(
    BuildContext context,
    LiveShiftOverviewEntity overview,
  ) {
    final colors = PlaySpotColors.of(context);
    showDialog(
      context: context,
      builder: (diagContext) => AlertDialog(
        backgroundColor: colors.surface,
        title: Text(
          AppStrings.forceCloseShift,
          style: TextStyle(color: colors.ink),
        ),
        content: Text(
          AppStrings.confirmForceCloseMsg(overview.cashierName ?? ''),
        ),
        actions: [
          AppButton(
            text: AppStrings.cancel,
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.pop(diagContext),
          ),
          AppButton(
            text: AppStrings.yesCloseIt,
            variant: AppButtonVariant.danger,
            onPressed: () {
              Navigator.pop(diagContext);
              _showCloseDialog(context, overview);
            },
          ),
        ],
      ),
    );
  }

  void _showCloseDialog(
    BuildContext context,
    LiveShiftOverviewEntity overview,
  ) {
    final shiftCubit = context.read<ShiftCubit>();
    final loginCubit = context.read<LoginCubit>();
    final user = loginCubit.state.user;

    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (diagContext) => CloseShiftDialog(
        onConfirm: (actualCash, notes) async {
          final shiftId = overview.shiftId;
          if (shiftId != null) {
            Navigator.pop(diagContext);
            await shiftCubit.closeShift(
              shiftId,
              actualCash,
              notes,
              user?.loungeId ?? '',
            );
            _refreshOverview();
            final closedShift = shiftCubit.state.lastClosedShift;
            if (context.mounted && closedShift != null) {
              showDialog(
                context: context,
                builder: (_) => ShiftHandoverSummaryDialog(shift: closedShift),
              );
            }
          }
        },
      ),
    );
  }
}
