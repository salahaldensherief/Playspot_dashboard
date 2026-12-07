import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text_field.dart';

class LoungePaymentMethodsSection extends StatelessWidget {
  final TextEditingController vodafoneCashController;
  final TextEditingController instapayController;

  const LoungePaymentMethodsSection({
    super.key,
    required this.vodafoneCashController,
    required this.instapayController,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.border),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.payment_rounded, color: colors.accent),
              SizedBox(width: 8.w),
              Text(
                AppStrings.paymentMethodsTitle,
                style: TextStyle(
                  color: colors.ink,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            AppStrings.paymentMethodsHint,
            style: TextStyle(color: colors.inkSecondary, fontSize: 12.sp),
          ),
          SizedBox(height: 16.h),
          AppTextField(
            controller: vodafoneCashController,
            label: AppStrings.vodafoneCashNumberStr,
            hintText: AppStrings.hintPhoneNumber,
          ),
          SizedBox(height: 16.h),
          AppTextField(
            controller: instapayController,
            label: AppStrings.instapayAccountStr,
            hintText: AppStrings.hintInstapay,
          ),
        ],
      ),
    );
  }
}
