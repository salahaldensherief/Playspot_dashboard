import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/core/router/router_keys.dart';
import 'planned_module_dialog.dart';

class _ModuleItem {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool isActive;
  final String? route;

  const _ModuleItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.isActive,
    this.route,
  });
}

class LoungeCapabilitiesGrid extends StatelessWidget {
  const LoungeCapabilitiesGrid({super.key});

  List<_ModuleItem> _getModules(PlaySpotColors colors) {
    return [
      _ModuleItem(
        title: AppStrings.tournamentsEngineTitle,
        description: AppStrings.tournamentsEngineDesc,
        icon: Icons.emoji_events_outlined,
        color: colors.warning,
        isActive: true,
        route: RouterKeys.loungeAdminTournaments,
      ),
      _ModuleItem(
        title: AppStrings.smartRebookTitle,
        description: AppStrings.smartRebookDesc,
        icon: Icons.sync_rounded,
        color: colors.accent,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.waitlistTitle,
        description: AppStrings.waitlistDesc,
        icon: Icons.notifications_active_outlined,
        color: colors.cyan,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.membershipsTitle,
        description: AppStrings.membershipsDesc,
        icon: Icons.card_membership_rounded,
        color: colors.purple,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.pricingRulesTitle,
        description: AppStrings.pricingRulesDesc,
        icon: Icons.price_change_outlined,
        color: colors.success,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.gamerCrmTitle,
        description: AppStrings.gamerCrmDesc,
        icon: Icons.group_add_outlined,
        color: colors.accent,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.missionsQuestsTitle,
        description: AppStrings.missionsQuestsDesc,
        icon: Icons.military_tech_outlined,
        color: colors.warning,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.groupSplitTitle,
        description: AppStrings.groupSplitDesc,
        icon: Icons.call_split_rounded,
        color: colors.cyan,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.auditTimelineTitle,
        description: AppStrings.auditTimelineDesc,
        icon: Icons.history_toggle_off_rounded,
        color: colors.danger,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.corporateEventsTitle,
        description: AppStrings.corporateEventsDesc,
        icon: Icons.celebration_outlined,
        color: colors.purple,
        isActive: false,
      ),
    ];
  }

  void _onModuleTap(BuildContext context, _ModuleItem item) {
    if (item.isActive && item.route != null) {
      context.go(item.route!);
    } else {
      showDialog(
        context: context,
        builder: (_) => PlannedModuleDialog(
          title: item.title,
          description: item.description,
          icon: item.icon,
          accentColor: item.color,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    final modules = _getModules(colors);

    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.all(16.r),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(colors),
          SizedBox(height: 16.h),
          LayoutBuilder(
            builder: (context, constraints) {
              final double crossAxisCount = constraints.maxWidth >= 1300
                  ? 5
                  : constraints.maxWidth >= 1000
                  ? 3
                  : constraints.maxWidth >= 600
                  ? 2
                  : (constraints.maxWidth > 400 ? 2 : 1);
              final double spacing = 12.w;
              final double itemWidth =
                  (constraints.maxWidth - (crossAxisCount - 1) * spacing) /
                  crossAxisCount;

              return Wrap(
                spacing: spacing,
                runSpacing: 12.h,
                children: modules.map((m) {
                  return SizedBox(
                    width: itemWidth,
                    child: _buildModuleTile(context, m),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(PlaySpotColors colors) {
    return Row(
      children: [
        Container(
          padding: EdgeInsetsDirectional.all(8.r),
          decoration: BoxDecoration(
            color: colors.purpleSoft,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            Icons.apps_rounded,
            color: colors.purple,
            size: 20.r,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.loungeOsModules,
                style: TextStyle(
                  color: colors.ink,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                AppStrings.loungeOsModulesSubtitle,
                style: TextStyle(
                  color: colors.inkSecondary,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModuleTile(BuildContext context, _ModuleItem item) {
    final colors = PlaySpotColors.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _onModuleTap(context, item),
        borderRadius: BorderRadius.circular(10.r),
        child: Container(
          constraints: BoxConstraints(minHeight: 110.h),
          padding: EdgeInsetsDirectional.all(12.r),
          decoration: BoxDecoration(
            color: colors.surfaceSunken,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: item.isActive
                  ? item.color.withValues(alpha: 0.4)
                  : colors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsetsDirectional.all(6.r),
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(item.icon, size: 18.r, color: item.color),
                  ),
                  _buildStatusChip(colors, item),
                ],
              ),
              SizedBox(height: 8.h),
              Text(
                item.title,
                style: TextStyle(
                  color: colors.ink,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 4.h),
              Text(
                item.description,
                style: TextStyle(
                  color: colors.inkSecondary,
                  fontSize: 10.sp,
                  height: 1.25,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(PlaySpotColors colors, _ModuleItem item) {
    if (item.isActive) {
      return Container(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: 6.w,
          vertical: 2.h,
        ),
        decoration: BoxDecoration(
          color: colors.successSoft,
          borderRadius: BorderRadius.circular(4.r),
        ),
        child: Text(
          AppStrings.moduleStatusActive,
          style: TextStyle(
            color: colors.success,
            fontSize: 10.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsetsDirectional.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        AppStrings.moduleStatusPlanned,
        style: TextStyle(
          color: colors.inkSecondary,
          fontSize: 10.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
