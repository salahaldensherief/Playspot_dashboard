import 'package:play_spot_dashboard/core/utils/operational_branch.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:play_spot_dashboard/core/router/router_keys.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/add_booking_dialog.dart';
import 'action_button.dart';

class QuickActionsCard extends StatelessWidget {
  final bool isSuperAdmin;

  const QuickActionsCard({super.key, this.isSuperAdmin = false});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    return Container(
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
          Text(
            AppStrings.quickActions,
            style: TextStyle(
              color: colors.ink,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 20.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: isSuperAdmin
                ? _buildSuperAdminActions(context, colors)
                : _buildLoungeOwnerActions(context, colors),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSuperAdminActions(
    BuildContext context,
    PlaySpotColors colors,
  ) {
    return [
      ActionButton(
        icon: Icons.add_business_outlined,
        label: AppStrings.addLounge,
        color: colors.purple,
        onTap: () => context.push(RouterKeys.superAdminLounges),
      ),
      ActionButton(
        icon: Icons.category_outlined,
        label: AppStrings.categories,
        color: colors.accent,
        onTap: () => context.push(RouterKeys.superAdminCategories),
      ),
      ActionButton(
        icon: Icons.people_outline,
        label: AppStrings.roleLabel,
        color: colors.cyan,
        onTap: () => context.push(RouterKeys.superAdminUsers),
      ),
      ActionButton(
        icon: Icons.payments_outlined,
        label: AppStrings.payouts,
        color: colors.success,
        onTap: () => context.push(RouterKeys.superAdminPayouts),
      ),
    ];
  }

  List<Widget> _buildLoungeOwnerActions(
    BuildContext context,
    PlaySpotColors colors,
  ) {
    final branch = context.operationalLoungeId(watch: true);
    final guard = branch == null
        ? null
        : BranchOperationGuard.capture(context, branch);
    final canCreate =
        guard != null &&
        (guard.allows('bookings.manage') || guard.allows('bookings_create'));
    return [
      if (canCreate)
        ActionButton(
          icon: Icons.add_circle_outline,
          label: AppStrings.newBooking,
          color: colors.accent,
          onTap: () {
            final loungeId = context.operationalLoungeId();
            if (loungeId != null) {
              showDialog(
                context: context,
                useRootNavigator: false,
                builder: (context) => AddBookingDialog(loungeId: loungeId),
              );
            }
          },
        ),
      ActionButton(
        icon: Icons.fastfood_outlined,
        label: AppStrings.extras,
        color: colors.purple,
        onTap: () => context.push(RouterKeys.loungeAdminExtras),
      ),
      ActionButton(
        icon: Icons.meeting_room_outlined,
        label: AppStrings.rooms,
        color: colors.success,
        onTap: () => context.push(RouterKeys.loungeAdminRooms),
      ),
      ActionButton(
        icon: Icons.live_tv_outlined,
        label: AppStrings.bookings,
        color: colors.cyan,
        onTap: () => context.push(RouterKeys.loungeAdminLiveOps),
      ),
    ];
  }
}
