import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/features/shifts/domain/entities/shift_entity.dart';

class ShiftKpiCards extends StatelessWidget {
  final List<ShiftEntity> shifts;
  final ShiftEntity? activeShift;

  const ShiftKpiCards({super.key, required this.shifts, this.activeShift});

  @override
  Widget build(BuildContext context) {
    if (shifts.any((s) => !s.financialsVisible) ||
        activeShift?.financialsVisible == false) {
      return Text(AppStrings.shiftFinancialsWithheld);
    }
    EasyLocalization.of(context);
    double totalRev = 0.0;
    double totalCash = 0.0;
    double totalDigital = 0.0;
    double totalExp = 0.0;
    double totalExpectedCash = 0.0;
    double totalDiscrepancy = 0.0;

    for (var shift in shifts) {
      totalRev += shift.totalRevenue;
      totalCash += (shift.cashRevenue ?? 0.0);
      totalDigital += (shift.digitalRevenue ?? 0.0);
      totalExp += (shift.expensesTotal ?? 0.0);
      totalExpectedCash += shift.calculatedExpectedCash;
      if (shift.status == 'closed') {
        totalDiscrepancy += shift.calculatedDiscrepancy;
      }
    }

    final bool isHealthy = totalDiscrepancy >= 0;
    final width = MediaQuery.sizeOf(context).width;
    final cards = _buildCardsList(
      context,
      totalRev,
      totalCash,
      totalDigital,
      totalExp,
      totalExpectedCash,
      totalDiscrepancy,
      isHealthy,
    );

    if (width < 600) {
      return Container(
        margin: EdgeInsets.only(bottom: 20.h),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10.w,
            mainAxisSpacing: 10.h,
            mainAxisExtent: 148.h,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) => cards[index],
        ),
      );
    } else if (width < 1200) {
      return Container(
        margin: EdgeInsets.only(bottom: 20.h),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12.w,
            mainAxisSpacing: 12.h,
            mainAxisExtent: 148.h,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) => cards[index],
        ),
      );
    } else {
      return Container(
        margin: EdgeInsets.only(bottom: 20.h),
        child: Row(
          children: cards
              .map(
                (card) => Expanded(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 5.w),
                    child: card,
                  ),
                ),
              )
              .toList(),
        ),
      );
    }
  }

  List<Widget> _buildCardsList(
    BuildContext context,
    double totalRev,
    double totalCash,
    double totalDigital,
    double totalExp,
    double totalExpectedCash,
    double totalDiscrepancy,
    bool isHealthy,
  ) {
    final colors = PlaySpotColors.of(context);
    return [
      // 1. Current Active Shift Card
      _buildCard(
        context: context,
        title: AppStrings.currentShift,
        value: activeShift != null
            ? (activeShift!.cashierName ?? AppStrings.active)
            : AppStrings.noActiveShiftTitle,
        subtitle: activeShift != null
            ? AppStrings.startingCashLabel(
                '${activeShift!.startingCash.toStringAsFixed(0)} ${AppStrings.egp}',
              )
            : AppStrings.clickToOpen,
        icon: Icons.account_circle_outlined,
        color: activeShift != null ? colors.success : colors.inkSecondary,
      ),

      // 2. Total Revenue Card
      _buildCard(
        context: context,
        title: AppStrings.totalRevenue,
        value: '${totalRev.toStringAsFixed(0)} ${AppStrings.egp}',
        subtitle: '${shifts.length} ${AppStrings.registeredShifts}',
        icon: Icons.payments_outlined,
        color: colors.accent,
      ),

      // 3. Cash Revenue Card
      _buildCard(
        context: context,
        title: AppStrings.cashRevenueTitle,
        value: '${totalCash.toStringAsFixed(0)} ${AppStrings.egp}',
        subtitle: AppStrings.actualCashDrawer,
        icon: Icons.point_of_sale_rounded,
        color: colors.success,
      ),

      // 4. Digital Revenue Card
      _buildCard(
        context: context,
        title: AppStrings.digitalRevenueTitle,
        value: '${totalDigital.toStringAsFixed(0)} ${AppStrings.egp}',
        subtitle: AppStrings.cardInstapayWallet,
        icon: Icons.credit_card_rounded,
        color: colors.warning,
      ),

      // 5. Total Expenses Card
      _buildCard(
        context: context,
        title: AppStrings.expensesAndDrops,
        value: '${totalExp.toStringAsFixed(0)} ${AppStrings.egp}',
        subtitle: AppStrings.expensesAndDropsSub,
        icon: Icons.receipt_long_outlined,
        color: colors.danger,
      ),

      // 6. Expected Cash & Discrepancy Health Status
      _buildCard(
        context: context,
        title: AppStrings.financialDiscrepancies,
        value: '${totalDiscrepancy.toStringAsFixed(0)} ${AppStrings.egp}',
        subtitle: isHealthy
            ? AppStrings.matchedOrSurplus
            : AppStrings.deficitReviewNeeded,
        icon: isHealthy
            ? Icons.check_circle_outline
            : Icons.warning_amber_rounded,
        color: isHealthy ? colors.success : colors.danger,
      ),
    ];
  }

  Widget _buildCard({
    required BuildContext context,
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    final colors = PlaySpotColors.of(context);
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: colors.surface,
        gradient: colors.isDark
            ? null
            : LinearGradient(
                colors: [
                  colors.surface,
                  Color.lerp(colors.surface, color, 0.045)!,
                ],
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
              ),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: colors.isDark
              ? colors.border
              : Color.lerp(colors.border, color, 0.22)!,
        ),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20.r),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: AppText.body(
                  title,
                  color: colors.inkSecondary,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          AppText.heading(
            value,
            fontSize: 18.sp,
            color: colors.ink,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 4.h),
          AppText.body(
            subtitle,
            color: colors.inkSecondary,
            fontSize: 11.sp,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
