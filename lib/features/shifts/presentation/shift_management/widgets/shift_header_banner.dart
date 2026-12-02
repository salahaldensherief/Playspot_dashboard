import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import '../../../domain/entities/shift_entity.dart';
import '../shift_cubit.dart';
import '../shift_state.dart';
import 'open_shift_dialog.dart';
import 'close_shift_dialog.dart';
import 'add_expense_dialog.dart';
import 'shift_handover_summary_dialog.dart';

class ShiftHeaderBanner extends StatelessWidget {
  const ShiftHeaderBanner({super.key});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocBuilder<LoginCubit, LoginState>(
      builder: (context, loginState) {
        final user = loginState.user;
        if (user == null || user.isSuperAdmin) return const SizedBox.shrink();
        final loungeId = user.loungeId ?? '';
        if (loungeId.isEmpty) return const SizedBox.shrink();

        return BlocBuilder<ShiftCubit, ShiftState>(
          builder: (context, state) {
            // If no active shift
            if (state.status == ShiftStatus.initial &&
                state.activeShift == null) {
              return _buildNoActiveShiftBanner(
                context,
                loungeId,
                isMandatory: user.isCashier,
              );
            }

            // If there is an active shift
            if (state.activeShift != null) {
              return _buildActiveShiftBanner(
                context,
                state.activeShift!,
                loungeId,
              );
            }

            return const SizedBox.shrink();
          },
        );
      },
    );
  }

  Widget _buildNoActiveShiftBanner(
    BuildContext context,
    String loungeId, {
    bool isMandatory = false,
  }) {
    final colors = PlaySpotColors.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      color: isMandatory ? colors.dangerSoft : colors.infoSoft,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12.w,
        runSpacing: 8.h,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isMandatory ? Icons.warning_amber_rounded : Icons.info_outline,
                color: isMandatory ? colors.danger : colors.accent,
                size: 20.r,
              ),
              SizedBox(width: 8.w),
              Text(
                AppStrings.noActiveShift,
                style: TextStyle(
                  color: isMandatory ? colors.danger : colors.ink,
                  fontWeight: FontWeight.bold,
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
          AppButton(
            text: AppStrings.openNewShift,
            onPressed: () => _showOpenShiftDialog(
              context,
              loungeId,
              isDismissible: !isMandatory,
            ),
            variant: AppButtonVariant.primary,
            height: 32.h,
          ),
        ],
      ),
    );
  }

  Widget _buildActiveShiftBanner(
    BuildContext context,
    ShiftEntity shift,
    String loungeId,
  ) {
    final startTime = DateFormat('hh:mm a').format(shift.startTime);
    final user = context.read<LoginCubit>().state.user;
    final bool isMyShift = user?.id == shift.cashierId;
    final permissions = context.watch<PermissionsCubit>();
    final canClose =
        user != null &&
        user.isActive &&
        !user.isBanned &&
        shift.loungeId == loungeId &&
        user.loungeId == loungeId &&
        (isMyShift || user.isLoungeAdmin) &&
        permissions.hasLoadedAccess(user.role.name, user.id, loungeId) &&
        permissions.hasPermission(
          'shift_close',
          userRole: user.role.name,
          userId: user.id,
        );

    final colors = PlaySpotColors.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: colors.isDark ? colors.successSoft : null,
        gradient: colors.isDark
            ? null
            : const LinearGradient(
                colors: [Color(0xFFECFDF5), Color(0xFFF0FDFA)],
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
              ),
        border: Border(
          bottom: BorderSide(
            color: colors.isDark
                ? colors.border
                : colors.success.withValues(alpha: 0.22),
          ),
        ),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: colors.success.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8.r,
                  height: 8.r,
                  decoration: BoxDecoration(
                    color: colors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  AppStrings.shiftActive,
                  style: TextStyle(
                    color: colors.success,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          _buildInfoItem(context, AppStrings.cashier, shift.cashierName ?? 'N/A'),
          _buildInfoItem(context, AppStrings.startTimeLabel, startTime),
          if (isMyShift) ...[
            AppButton(
              text: AppStrings.recordExpense,
              icon: Icons.receipt_long_outlined,
              variant: AppButtonVariant.outlined,
              height: 32.h,
              onPressed: () => _showAddExpenseDialog(context, shift, loungeId),
            ),
            if (canClose)
              AppButton(
                text: AppStrings.closeShift,
                onPressed: () =>
                    _showCloseShiftDialog(context, shift, loungeId),
                variant: AppButtonVariant.outlined,
                height: 32.h,
              ),
          ] else if (canClose) ...[
            AppButton(
              text: 'close_shift_handover'.tr(),
              onPressed: () => _showCloseShiftDialog(context, shift, loungeId),
              variant: AppButtonVariant.outlined,
              height: 32.h,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, String label, String value) {
    final colors = PlaySpotColors.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label:',
          style: TextStyle(color: colors.inkSecondary, fontSize: 13.sp),
        ),
        SizedBox(width: 4.w),
        Text(
          value,
          style: TextStyle(
            color: colors.ink,
            fontSize: 13.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _showOpenShiftDialog(
    BuildContext context,
    String loungeId, {
    bool isDismissible = true,
  }) {
    final shiftCubit = context.read<ShiftCubit>();
    final loginCubit = context.read<LoginCubit>();
    final permissionsCubit = context.read<PermissionsCubit>();

    showDialog(
      context: context,
      barrierDismissible: isDismissible,
      builder: (diagContext) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: shiftCubit),
          BlocProvider.value(value: loginCubit),
          BlocProvider.value(value: permissionsCubit),
        ],
        child: OpenShiftDialog(
          isDismissible: isDismissible,
          onConfirm: (startingCash) async {
            await shiftCubit.openShift(loungeId, startingCash);
            if (diagContext.mounted &&
                shiftCubit.state.activeShift != null &&
                shiftCubit.state.status != ShiftStatus.error) {
              Navigator.pop(diagContext);
            }
          },
        ),
      ),
    );
  }

  void _showCloseShiftDialog(
    BuildContext context,
    ShiftEntity shift,
    String loungeId,
  ) {
    final shiftCubit = context.read<ShiftCubit>();
    final loginCubit = context.read<LoginCubit>();
    final permissionsCubit = context.read<PermissionsCubit>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (diagContext) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: shiftCubit),
          BlocProvider.value(value: loginCubit),
          BlocProvider.value(value: permissionsCubit),
        ],
        child: CloseShiftDialog(
          expectedCash: shift.expectedCash,
          onConfirm: (actualCash, notes) async {
            Navigator.pop(diagContext);
            await shiftCubit.closeShift(shift.id, actualCash, notes, loungeId);
            final closedShift = shiftCubit.state.lastClosedShift;
            if (context.mounted &&
                closedShift != null &&
                closedShift.id == shift.id) {
              showDialog(
                context: context,
                builder: (_) => ShiftHandoverSummaryDialog(shift: closedShift),
              );
            }
          },
        ),
      ),
    );
  }

  void _showAddExpenseDialog(
    BuildContext context,
    ShiftEntity shift,
    String loungeId,
  ) {
    final shiftCubit = context.read<ShiftCubit>();
    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (diagContext) => BlocProvider.value(
        value: shiftCubit,
        child: AddExpenseDialog(shiftId: shift.id, loungeId: loungeId),
      ),
    );
  }
}
