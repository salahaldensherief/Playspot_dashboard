import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/layouts/dashboard_layout.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text_field.dart';
import '../../../../art_core/widgets/app_avatar.dart';
import '../login/login_cubit.dart';
import '../login/login_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginCubit, LoginState>(
      builder: (context, loginState) {
        final user = loginState.user;
        final colors = PlaySpotColors.of(context);

        return DashboardLayout(
          title: AppStrings.myProfile,
          activeRoute: AppStrings.myProfile,
          child: Center(
            child: Container(
              width: 600.w,
              padding: EdgeInsets.all(32.r),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: colors.border),
                boxShadow: colors.cardShadow,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildAvatar(context, user?.avatarUrl, user?.name ?? ''),
                  SizedBox(height: 32.h),
                  AppTextField(
                    label: AppStrings.fullNameLabel,
                    initialValue: user?.name,
                    readOnly: true,
                  ),
                  SizedBox(height: 20.h),
                  AppTextField(
                    label: AppStrings.emailAddressLabel,
                    initialValue: user?.email,
                    readOnly: true,
                  ),
                  SizedBox(height: 20.h),
                  AppTextField(
                    label: AppStrings.roleLabel,
                    initialValue: user?.role
                        .toString()
                        .split('.')
                        .last
                        .toUpperCase(),
                    readOnly: true,
                  ),
                  SizedBox(height: 20.h),
                  AppTextField(
                    label: AppStrings.userCity,
                    initialValue:
                        user?.getDisplayCityName(
                          languageCode: context.locale.languageCode,
                        ) ??
                        user?.displayCityName ??
                        AppStrings.notSpecified,
                    readOnly: true,
                  ),
                  SizedBox(height: 16.h),
                  if (loginState.locationErrorMessage != null) ...[
                    Text(
                      loginState.locationErrorMessage!,
                      style: TextStyle(
                        color: colors.danger,
                        fontSize: 12.sp,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12.h),
                  ],
                  AppButton(
                    text: AppStrings.updateMyLocation,
                    variant: AppButtonVariant.gradient,
                    isLoading: loginState.isLoadingLocation,
                    onPressed: () =>
                        context.read<LoginCubit>().updateUserLocation(),
                  ),
                  SizedBox(height: 20.h),
                  AppButton(
                    text: AppStrings.changePassword,
                    variant: AppButtonVariant.outlined,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(AppStrings.underConstruction)),
                      );
                    },
                  ),
                  SizedBox(height: 16.h),
                  AppButton(
                    text: AppStrings.logout,
                    variant: AppButtonVariant.primary,
                    onPressed: () => context.read<LoginCubit>().logout(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatar(BuildContext context, String? url, String name) {
    final colors = PlaySpotColors.of(context);
    return Stack(
      children: [
        AppAvatar(
          radius: 60.r,
          imageUrl: url,
          backgroundColor: colors.surfaceSunken,
          fallback: AppText.heading(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            fontSize: 40.sp,
            color: colors.purple,
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppStrings.underConstruction)),
              );
            },
            child: Container(
              padding: EdgeInsets.all(8.r),
              decoration: BoxDecoration(
                color: colors.accent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.camera_alt,
                color: colors.onAccent,
                size: 20.r,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
