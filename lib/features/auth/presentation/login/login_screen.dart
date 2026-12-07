import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/assets_manager.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/theme/theme_mode_controller.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text_field.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/logo/logo_widget.dart';
import 'package:play_spot_dashboard/core/responsive/responsive.dart';
import 'package:play_spot_dashboard/core/utils/app_validator.dart';
import 'login_cubit.dart';
import 'login_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocListener<LoginCubit, LoginState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == LoginStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage ?? AppStrings.error)),
          );
        }
      },
      child: Scaffold(
        backgroundColor: PlaySpotColors.of(context).canvas,
        body: Stack(
          children: [
            _buildBackgroundGlows(),
            Positioned(
              top: 16,
              right: 16,
              child: _buildThemeToggle(),
            ),
            Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLogo(),
                      SizedBox(height: 48.h),
                      _buildLoginCard(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeToggle() {
    return AnimatedBuilder(
      animation: ThemeModeController.instance,
      builder: (context, _) {
        final mode = ThemeModeController.instance.mode;
        return IconButton(
          tooltip: switch (mode) {
            ThemeMode.system => 'System theme',
            ThemeMode.light => 'Light theme',
            ThemeMode.dark => 'Dark theme',
          },
          onPressed: () => ThemeModeController.instance.cycle(),
          icon: Icon(switch (mode) {
            ThemeMode.system => Icons.brightness_auto,
            ThemeMode.light => Icons.light_mode,
            ThemeMode.dark => Icons.dark_mode,
          }),
        );
      },
    );
  }

  Widget _buildBackgroundGlows() {
    final colors = PlaySpotColors.of(context);
    return Stack(
      children: [
        Positioned(
          top: -100.h,
          left: -100.w,
          child: Container(
            width: 300.r,
            height: 300.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.accent.withValues(alpha: 0.05),
            ),
          ),
        ),
        Positioned(
          bottom: -100.h,
          right: -100.w,
          child: Container(
            width: 300.r,
            height: 300.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.danger.withValues(alpha: 0.05),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogo() {
    final colors = PlaySpotColors.of(context);
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(10.r),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0F),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: colors.border),
          ),
          child: Image.asset(
            AssetsManager.logo,
            width: 70.r,
            height: 70.r,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => LogoWidget(
              fontSize: 40.sp,
              width: 44.w,
              height: 44.h,
              color: colors.accent,
            ),
          ),
        ),
        SizedBox(height: 16.h),
        Text(
          AppStrings.appName,
          style: TextStyle(fontSize: 14.sp, color: colors.inkSecondary),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
    final colors = PlaySpotColors.of(context);
    return Container(
      width: Responsive.isMobile(context) ? double.infinity : 450.w,
      padding: EdgeInsets.all(32.r),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                AppStrings.welcomeBack,
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: colors.ink,
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Center(
              child: Text(
                AppStrings.signInAccount,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: colors.inkSecondary,
                ),
              ),
            ),
            SizedBox(height: 32.h),
            AppTextField(
              label: AppStrings.email,
              hintText: AppStrings.emailHint,
              controller: _emailController,
              prefixIcon: Icons.email_outlined,
              validator: AppValidator.validateEmail,
            ),
            SizedBox(height: 24.h),
            AppTextField(
              label: AppStrings.password,
              hintText: AppStrings.passwordHint,
              controller: _passwordController,
              isPassword: true,
              prefixIcon: Icons.lock_outline,
              validator: AppValidator.validatePassword,
            ),
            SizedBox(height: 32.h),
            _buildLoginButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    return BlocSelector<LoginCubit, LoginState, bool>(
      selector: (state) => state.status == LoginStatus.loading,
      builder: (context, isLoading) {
        return AppButton(
          text: AppStrings.signIn,
          variant: AppButtonVariant.gradient,
          width: double.infinity,
          isLoading: isLoading,
          onPressed: () {
            if (_formKey.currentState?.validate() == true) {
              context.read<LoginCubit>().login(
                _emailController.text.trim(),
                _passwordController.text.trim(),
                context: context,
              );
            }
          },
        );
      },
    );
  }
}


