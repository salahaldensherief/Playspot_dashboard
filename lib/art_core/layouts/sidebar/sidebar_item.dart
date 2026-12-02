import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';

class SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const SidebarItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = PlaySpotColors.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: Container(
        decoration: BoxDecoration(
          gradient: isActive && !colors.isDark
              ? LinearGradient(
                  colors: [
                    colors.accent.withValues(alpha: 0.13),
                    colors.purple.withValues(alpha: 0.08),
                  ],
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                )
              : null,
          color: isActive && colors.isDark ? colors.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
          border: isActive
              ? Border.all(
                  color: colors.accent.withValues(alpha: 0.32),
                )
              : null,
          boxShadow: isActive && !colors.isDark
              ? [
                  BoxShadow(
                    color: colors.accent.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: ListTile(
            leading: Icon(
              icon,
              color: isActive ? colors.accent : colors.inkSecondary,
              size: 20.r,
            ),
            title: Text(
              label,
              style: TextStyle(
                color: isActive ? colors.ink : colors.inkSecondary,
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            onTap: () {
              if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
                Navigator.of(context).pop();
              }
              onTap();
            },
            dense: true,
          ),
        ),
      ),
    );
  }
}
