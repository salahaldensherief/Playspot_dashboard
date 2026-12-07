import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_adaptive_page_header.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_empty_state_widget.dart';
import 'package:play_spot_dashboard/art_core/widgets/data_table_widget.dart';
import 'package:play_spot_dashboard/art_core/widgets/shimmer_loading.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text_field.dart';
import 'package:play_spot_dashboard/core/utils/permission_extension.dart';
import 'package:play_spot_dashboard/core/utils/operational_branch.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:play_spot_dashboard/art_core/widgets/status_badge.dart';

import '../../domain/entities/shift_entity.dart';
import '../shift_management/shift_cubit.dart';
import '../shift_management/shift_state.dart';
import '../shift_management/widgets/shift_kpi_cards.dart';
import '../shift_management/widgets/shift_filters_bar.dart';
import '../shift_management/widgets/shift_details_modal.dart';

class ShiftHistoryScreen extends StatefulWidget {
  const ShiftHistoryScreen({super.key});

  @override
  State<ShiftHistoryScreen> createState() => _ShiftHistoryScreenState();
}

class _ShiftHistoryScreenState extends State<ShiftHistoryScreen> {
  String _filterPeriod = 'all';
  String _filterStatus = 'all';
  String _searchQuery = '';
  String? _requestedScope;

  void _refreshHistory() {
    if (!mounted) return;
    final user = context.read<LoginCubit>().state.user;
    final scope = context.operationalLoungeId();
    if (user == null ||
        !user.isActive ||
        user.isBanned ||
        (!user.isSuperAdmin && scope == null) ||
        !context.hasPermission('shifts_view')) {
      return;
    }
    _requestedScope = scope ?? 'global';
    context.read<ShiftCubit>().fetchShiftHistory(loungeId: scope);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshHistory();
    });
  }

  List<ShiftEntity> _applyFilters(List<ShiftEntity> rawShifts) {
    return rawShifts.where((shift) {
      if (_filterStatus == 'open' && shift.status != 'open') return false;
      if (_filterStatus == 'closed' && shift.status != 'closed') return false;
      if (_filterStatus == 'approved' &&
          (!shift.isApproved || shift.status != 'closed')) {
        return false;
      }
      if (_filterStatus == 'unapproved' &&
          (shift.isApproved || shift.status != 'closed')) {
        return false;
      }

      if (_searchQuery.isNotEmpty) {
        final cashier = (shift.cashierName ?? '').toLowerCase();
        if (!cashier.contains(_searchQuery.toLowerCase())) return false;
      }

      if (_filterPeriod != 'all') {
        final now = DateTime.now();
        final start = shift.startTime;
        if (_filterPeriod == 'today') {
          final isSameDay =
              start.year == now.year &&
              start.month == now.month &&
              start.day == now.day;
          if (!isSameDay) return false;
        } else if (_filterPeriod == 'week') {
          final diffDays = now.difference(start).inDays;
          if (diffDays > 7) return false;
        } else if (_filterPeriod == 'month') {
          final isSameMonth =
              start.year == now.year && start.month == now.month;
          if (!isSameMonth) return false;
        }
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final scope = context.operationalLoungeId(watch: true);
    final user = context.watch<LoginCubit>().state.user;
    final permissions = context.watch<PermissionsCubit>();
    final allowed =
        user != null &&
        user.isActive &&
        !user.isBanned &&
        context.hasPermission('shifts_view') &&
        (user.isSuperAdmin ||
            scope != null &&
                permissions.hasLoadedAccess(user.role.name, user.id, scope));
    if (!allowed) {
      return Center(child: Text(AppStrings.unauthorizedAccessMsg));
    }
    if (_requestedScope != (scope ?? 'global')) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _refreshHistory());
    }
    final isCompact = MediaQuery.sizeOf(context).width < 700;
    return Padding(
      padding: EdgeInsets.all(isCompact ? 12.r : 24.r),
      child: BlocBuilder<ShiftCubit, ShiftState>(
        builder: (context, state) {
          if (state.status.isLoading ||
              _requestedScope != (scope ?? 'global')) {
            return const TableShimmer(columns: 9);
          }

          final filteredShifts = _applyFilters(
            state.shifts
                .where(
                  (s) =>
                      scope != null ? s.loungeId == scope : user.isSuperAdmin,
                )
                .toList(),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppAdaptivePageHeader(
                title: AppStrings.shifts,
                subtitle: AppStrings.shiftsHistorySubtitle,
                primaryAction: AppButton(
                  text: AppStrings.refresh,
                  icon: Icons.refresh,
                  variant: AppButtonVariant.outlined,
                  onPressed: _refreshHistory,
                ),
              ),
              SizedBox(height: 16.h),

              ShiftKpiCards(
                shifts: filteredShifts,
                activeShift:
                    scope != null && state.activeShift?.loungeId != scope
                    ? null
                    : state.activeShift,
              ),

              ShiftFiltersBar(
                onFilterChanged: (period, status, search) {
                  setState(() {
                    _filterPeriod = period;
                    _filterStatus = status;
                    _searchQuery = search;
                  });
                },
              ),

              Expanded(
                child: filteredShifts.isEmpty
                    ? AppEmptyStateWidget(
                        icon: Icons.history_toggle_off_rounded,
                        title: AppStrings.noShiftHistoryFound,
                        actionText: AppStrings.refresh,
                        onActionTextPressed: _refreshHistory,
                      )
                    : isCompact
                    ? ListView.separated(
                        itemCount: filteredShifts.length,
                        separatorBuilder: (context, index) =>
                            SizedBox(height: 10.h),
                        itemBuilder: (context, index) =>
                            _buildShiftCard(context, filteredShifts[index]),
                      )
                    : _buildShiftTable(context, filteredShifts),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildShiftTable(BuildContext context, List<ShiftEntity> shifts) {
    final canApprove = context.hasPermission('shifts_approve');
    final colors = PlaySpotColors.of(context);
    return SingleChildScrollView(
      child: DataTableWidget(
        columns: [
          AppStrings.date,
          AppStrings.closeTime,
          AppStrings.cashier,
          AppStrings.startingCash,
          AppStrings.cashRevenueTitle,
          AppStrings.digitalRevenueTitle,
          AppStrings.expensesAndDrops,
          AppStrings.expectedCash,
          AppStrings.actualCash,
          AppStrings.discrepancy,
          AppStrings.status,
          AppStrings.actions,
        ],
        rows: shifts.map((shift) {
          final discrepancy = shift.calculatedDiscrepancy;
          final isHealthy = discrepancy >= 0;
          final startStr = DateFormat(
            'MMM dd, hh:mm a',
          ).format(shift.startTime);
          final endStr = shift.endTime != null
              ? DateFormat('hh:mm a').format(shift.endTime!)
              : AppStrings.currentShiftOngoing;

          return DataRow(
            cells: [
              DataCell(
                Text(
                  startStr,
                  style: TextStyle(color: colors.ink),
                ),
              ),
              DataCell(
                Text(
                  endStr,
                  style: TextStyle(color: colors.inkSecondary),
                ),
              ),
              DataCell(
                Text(
                  shift.cashierName ?? AppStrings.system,
                  style: TextStyle(
                    color: colors.ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _moneyCell(
                shift.financialsVisible ? shift.startingCash : null,
                colors.ink,
              ),
              _moneyCell(shift.cashRevenue, colors.success),
              _moneyCell(shift.digitalRevenue, colors.warning),
              _moneyCell(shift.expensesTotal, colors.danger),
              _moneyCell(
                shift.financialsVisible ? shift.calculatedExpectedCash : null,
                colors.accent,
              ),
              DataCell(
                Text(
                  shift.actualCash != null
                      ? '${shift.actualCash!.toStringAsFixed(0)} ${AppStrings.egp}'
                      : AppStrings.notAvailable,
                  style: TextStyle(color: colors.ink),
                ),
              ),
              DataCell(
                shift.status == 'closed' && shift.financialsVisible
                    ? Text(
                        '${discrepancy.toStringAsFixed(0)} ${AppStrings.egp}',
                        style: TextStyle(
                          color: isHealthy ? colors.success : colors.danger,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : Text(
                        AppStrings.notAvailable,
                        style: TextStyle(color: colors.inkSecondary),
                      ),
              ),
              DataCell(_buildStatusBadge(shift)),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppButton(
                      text: AppStrings.details,
                      variant: AppButtonVariant.outlined,
                      height: 30.h,
                      onPressed: () => _showDetailsModal(context, shift),
                    ),
                    if (shift.status == 'closed' &&
                        !shift.isApproved &&
                        canApprove) ...[
                      SizedBox(width: 8.w),
                      AppButton(
                        text: AppStrings.approve,
                        height: 30.h,
                        onPressed: () => _showApproveDialog(context, shift),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  DataCell _moneyCell(double? amount, Color color) {
    return DataCell(
      Text(
        amount == null
            ? AppStrings.shiftFinancialsWithheld
            : '${amount.toStringAsFixed(0)} ${AppStrings.egp}',
        style: TextStyle(color: color),
      ),
    );
  }

  Widget _buildShiftCard(BuildContext context, ShiftEntity shift) {
    final discrepancy = shift.calculatedDiscrepancy;
    final canApprove = context.hasPermission('shifts_approve');
    final colors = PlaySpotColors.of(context);
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: colors.border),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat('MMM dd, hh:mm a').format(shift.startTime),
                  style: TextStyle(
                    color: colors.ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _buildStatusBadge(shift),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            shift.cashierName ?? AppStrings.system,
            style: TextStyle(color: colors.inkSecondary),
          ),
          Divider(height: 20.h, color: colors.border),
          _shiftValue(colors, AppStrings.cashRevenueTitle, shift.cashRevenue),
          _shiftValue(
            colors,
            AppStrings.digitalRevenueTitle,
            shift.digitalRevenue,
          ),
          _shiftValue(colors, AppStrings.expensesAndDrops, shift.expensesTotal),
          _shiftValue(
            colors,
            AppStrings.expectedCash,
            shift.financialsVisible ? shift.calculatedExpectedCash : null,
          ),
          _shiftValue(colors, AppStrings.actualCash, shift.actualCash),
          if (shift.status == 'closed' && shift.financialsVisible)
            _shiftValue(
              colors,
              AppStrings.discrepancy,
              discrepancy,
              color: discrepancy >= 0 ? colors.success : colors.danger,
            ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: AppStrings.details,
                  variant: AppButtonVariant.outlined,
                  onPressed: () => _showDetailsModal(context, shift),
                ),
              ),
              if (shift.status == 'closed' &&
                  !shift.isApproved &&
                  canApprove) ...[
                SizedBox(width: 8.w),
                Expanded(
                  child: AppButton(
                    text: AppStrings.approve,
                    onPressed: () => _showApproveDialog(context, shift),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _shiftValue(
    PlaySpotColors colors,
    String label,
    double? amount, {
    Color? color,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: colors.inkSecondary),
            ),
          ),
          Text(
            amount == null
                ? AppStrings.notAvailable
                : '${amount.toStringAsFixed(0)} ${AppStrings.egp}',
            style: TextStyle(
              color: color ?? colors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(ShiftEntity shift) {
    if (shift.status == 'open') {
      return StatusBadge.info(AppStrings.active.toUpperCase());
    }

    if (shift.isApproved) {
      return StatusBadge.success(AppStrings.approved.toUpperCase());
    }

    return StatusBadge.warning(AppStrings.pendingApproval.toUpperCase());
  }

  void _showDetailsModal(BuildContext context, ShiftEntity shift) {
    final scope = context.operationalLoungeId();
    if ((scope != null && scope != shift.loungeId) ||
        !context.hasPermission('shifts_view')) {
      return;
    }
    final cubit = context.read<ShiftCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: cubit,
        child: ShiftDetailsModal(shift: shift),
      ),
    );
  }

  void _showApproveDialog(BuildContext context, ShiftEntity shift) {
    var notes = '';
    final user = context.read<LoginCubit>().state.user;
    final cubit = context.read<ShiftCubit>();
    final permissions = context.read<PermissionsCubit>();
    final revision = permissions.state.accessRevision;
    final scope = context.operationalLoungeId();
    bool canApprove() =>
        context.mounted &&
        context.read<LoginCubit>().state.user?.isActive == true &&
        context.read<LoginCubit>().state.user?.isBanned == false &&
        context.read<LoginCubit>().state.user?.id == user?.id &&
        permissions.state.accessRevision == revision &&
        context.hasPermission('shifts_approve') &&
        (scope == shift.loungeId ||
            (scope == null && user?.isSuperAdmin == true));
    if (!canApprove()) return;

    final colors = PlaySpotColors.of(context);
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Container(
          width: 420.w,
          padding: EdgeInsets.all(24.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.heading(AppStrings.approveShift, fontSize: 18.sp),
              SizedBox(height: 16.h),
              AppText.body(AppStrings.shiftNumber(shift.id)),
              AppText.body(
                AppStrings.cashierLabelText(
                  shift.cashierName ?? AppStrings.system,
                ),
              ),
              AppText.body(
                AppStrings.cashDiscrepancyLabel(
                  shift.financialsVisible
                      ? '${shift.calculatedDiscrepancy.toStringAsFixed(2)} ${AppStrings.egp}'
                      : AppStrings.shiftFinancialsWithheld,
                ),
              ),
              SizedBox(height: 16.h),
              AppTextField(
                label: AppStrings.managerNotes,
                hintText: AppStrings.managerNotesPrompt,
                onChanged: (value) => notes = value,
                maxLines: 3,
              ),
              SizedBox(height: 24.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton(
                    text: AppStrings.cancel,
                    variant: AppButtonVariant.outlined,
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                  SizedBox(width: 12.w),
                  AppButton(
                    text: AppStrings.approve,
                    onPressed: () {
                      if (!canApprove()) return;
                      cubit.approveShift(
                        shift.id,
                        user?.id ?? '',
                        notes.trim().isEmpty ? null : notes.trim(),
                        loungeId: scope,
                      );
                      Navigator.pop(dialogContext);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
