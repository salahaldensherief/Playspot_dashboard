import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/responsive/responsive.dart';
import '../../features/permissions/presentation/cubit/permissions_cubit.dart';
import '../../features/permissions/presentation/cubit/permissions_state.dart';
import '../app_strings.dart';
import '../assets_manager.dart';
import '../theme/play_spot_theme.dart';
import '../widgets/app_dialog.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/auth/presentation/login/login_cubit.dart';
import '../../features/auth/presentation/login/login_state.dart';
import 'sidebar/sidebar_item.dart';
import 'sidebar/sidebar_navigation_items.dart';

class DashboardSidebar extends StatelessWidget {
  final String activeRoute;
  const DashboardSidebar({super.key, required this.activeRoute});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginCubit, LoginState>(
      buildWhen: (prev, curr) => prev.user != curr.user,
      builder: (context, state) {
        final user = state.user;
        final isSuperAdmin = user?.isSuperAdmin ?? false;

        return BlocBuilder<PermissionsCubit, PermissionsState>(
          buildWhen: (prev, curr) =>
              prev.status != curr.status ||
              prev.userPermissions != curr.userPermissions,
          builder: (context, permState) {
            final double sidebarWidth = Responsive.isDesktop(context)
                ? 260.0
                : 280.0;
            final colors = PlaySpotColors.of(context);

            return Container(
              width: sidebarWidth,
              decoration: BoxDecoration(
                color: colors.surface,
                border: BorderDirectional(
                  end: BorderSide(color: colors.border),
                ),
              ),
              child: Column(
                children: [
                  SizedBox(height: 24.h),
                  _buildLogo(context, user),
                  SizedBox(height: 20.h),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: SidebarNavigationItems(
                        isSuperAdmin: isSuperAdmin,
                        user: user,
                        activeRoute: activeRoute,
                      ),
                    ),
                  ),
                  Divider(color: colors.border, height: 1),
                  SidebarItem(
                    icon: Icons.language,
                    label: context.locale.languageCode == 'en'
                        ? 'العربية'
                        : 'English',
                    isActive: false,
                    onTap: () {
                      if (context.locale.languageCode == 'en') {
                        context.setLocale(const Locale('ar'));
                      } else {
                        context.setLocale(const Locale('en'));
                      }
                    },
                  ),
                  SidebarItem(
                    icon: Icons.logout,
                    label: AppStrings.logout,
                    isActive: false,
                    onTap: () => _showLogoutConfirmation(context),
                  ),
                  SizedBox(height: 16.h),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showLogoutConfirmation(BuildContext context) async {
    final confirmed = await AppDialog.confirm(
      context: context,
      title: AppStrings.logoutConfirmation,
      message: AppStrings.logoutWarning,
      confirmText: AppStrings.logout,
      confirmColor: PlaySpotColors.of(context).danger,
    );

    if (confirmed == true && context.mounted) {
      context.read<LoginCubit>().logout();
    }
  }

  String _getRoleLabel(UserEntity user) {
    if (user.role == UserRole.superAdmin) return AppStrings.superAdmin;
    if (user.role == UserRole.owner) return AppStrings.loungeOwnerLabel;
    if (user.role == UserRole.manager) return AppStrings.loungeManager;
    if (user.role == UserRole.cashier) return AppStrings.cashierLabel;
    return AppStrings.roleStaff;
  }

  Widget _buildLogo(BuildContext context, UserEntity? user) {
    final colors = PlaySpotColors.of(context);
    final String roleLabel = user != null
        ? _getRoleLabel(user)
        : AppStrings.roleStaff;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Directionality(
        textDirection: ui.TextDirection.ltr,
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(4.r),
              decoration: BoxDecoration(
                color: colors.purpleSoft,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6.r),
                child: Image.asset(
                  AssetsManager.logo,
                  width: 32.r,
                  height: 32.r,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.sports_esports,
                    color: colors.accent,
                    size: 24.r,
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.appName,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(
                      color: colors.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      fontFamily: 'Orbitron',
                      fontFamilyFallback: const ['Tajawal'],
                    ),
                  ),
                  Text(
                    roleLabel,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(
                      color: colors.inkSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
