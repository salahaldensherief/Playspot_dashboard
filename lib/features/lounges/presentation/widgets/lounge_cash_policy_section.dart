import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text_field.dart';

class LoungeCashPolicySection extends StatelessWidget {
  final bool allowCashPayment;
  final bool requirePrepaidFirstTime;
  final TextEditingController gracePeriodController;
  final bool canEdit;
  final ValueChanged<bool> onAllowCashChanged;
  final ValueChanged<bool> onRequirePrepaidChanged;

  const LoungeCashPolicySection({
    super.key,
    required this.allowCashPayment,
    required this.requirePrepaidFirstTime,
    required this.gracePeriodController,
    required this.canEdit,
    required this.onAllowCashChanged,
    required this.onRequirePrepaidChanged,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: colors.border),
            boxShadow: colors.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.payments_outlined, color: colors.warning),
                  SizedBox(width: 8.w),
                  Text(
                    AppStrings.cashPoliciesTitle,
                    style: TextStyle(
                      color: colors.ink,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Material(
                color: Colors.transparent,
                child: SwitchListTile(
                  value: allowCashPayment,
                  onChanged: canEdit ? onAllowCashChanged : null,
                  activeThumbColor: colors.accent,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    AppStrings.allowCashPaymentLabel,
                    style: TextStyle(
                      color: colors.ink,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    AppStrings.allowCashPaymentHint,
                    style: TextStyle(
                      color: colors.inkSecondary,
                      fontSize: 11.5.sp,
                    ),
                  ),
                ),
              ),
              Divider(color: colors.border),
              Material(
                color: Colors.transparent,
                child: SwitchListTile(
                  value: requirePrepaidFirstTime,
                  onChanged: canEdit ? onRequirePrepaidChanged : null,
                  activeThumbColor: colors.warning,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    AppStrings.requirePrepaidFirstTimeLabel,
                    style: TextStyle(
                      color: colors.ink,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    AppStrings.requirePrepaidFirstTimeHint,
                    style: TextStyle(
                      color: colors.inkSecondary,
                      fontSize: 11.5.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 20.h),
        Container(
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: colors.border),
            boxShadow: colors.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.timer_outlined, color: colors.purple),
                  SizedBox(width: 8.w),
                  Text(
                    AppStrings.cashGracePeriodLabel,
                    style: TextStyle(
                      color: colors.ink,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              Text(
                AppStrings.cashGracePeriodHint,
                style: TextStyle(
                  color: colors.inkSecondary,
                  fontSize: 12.sp,
                ),
              ),
              SizedBox(height: 16.h),
              AppTextField(
                controller: gracePeriodController,
                label: AppStrings.gracePeriodFieldLabel,
                hintText: AppStrings.hintMinutes,
                keyboardType: TextInputType.number,
                enabled: canEdit,
                prefixIcon: Icons.access_time_rounded,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppStrings.gracePeriodRequiredError;
                  }
                  final parsed = int.tryParse(value.trim());
                  if (parsed == null) {
                    return AppStrings.invalidNumberError;
                  }
                  if (parsed < 0 || parsed > 1440) {
                    return AppStrings.gracePeriodRangeError;
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
