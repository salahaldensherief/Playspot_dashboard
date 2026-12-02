import '../../features/knowledge/presentation/contextual_knowledge_button.dart';
import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/core/responsive/app_breakpoints.dart';
import '../theme/play_spot_theme.dart';
import '../theme/theme_mode_controller.dart';
import 'top_bar/top_bar_audio_toggle.dart';
import 'top_bar/top_bar_branch_switcher.dart';
import 'top_bar/top_bar_lounge_status_toggle.dart';
import 'top_bar/top_bar_notification_bell.dart';
import 'top_bar/top_bar_shift_indicator.dart';
import 'top_bar/top_bar_user_profile.dart';

class DashboardTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showMenuButton;

  const DashboardTopBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.showMenuButton = false,
  });

  static double get _defaultHeight => 64.0;

  @override
  Widget build(BuildContext context) {
    final colors = PlaySpotColors.of(context);
    final isMobile = AppBreakpoints.isMobile(context);
    final isCompact = MediaQuery.sizeOf(context).width < 1024;
    final horizontalPadding = isMobile ? 12.0 : 24.0;

    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      decoration: BoxDecoration(
        color: colors.isDark ? colors.canvas : colors.surface,
        border: Border(bottom: BorderSide(color: colors.border)),
        boxShadow: colors.isDark
            ? null
            : [
                BoxShadow(
                  color: colors.accent.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: isCompact
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      if (showMenuButton)
                        IconButton(
                          icon: Icon(
                            Icons.menu,
                            color: colors.ink,
                          ),
                          onPressed: () => Scaffold.of(context).openDrawer(),
                        ),
                      ?leading,
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isMobile ? 16 : 20,
                            fontWeight: FontWeight.bold,
                            color: colors.ink,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const TopBarBranchSwitcher(),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (actions != null)
                        ...actions!
                      else ...[
                        const TopBarShiftIndicator(),
                        const TopBarLoungeStatusToggle(),
                        const TopBarAudioToggle(),
                        const TopBarNotificationBell(),
                      ],
                      const _ThemeModeButton(),
                      const ContextualKnowledgeButton(),
                      const TopBarUserProfile(),
                    ],
                  ),
                ],
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left Side: Title & Menu/Leading & Branch Switcher
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showMenuButton) ...[
                        IconButton(
                          icon: Icon(
                            Icons.menu,
                            color: colors.ink,
                          ),
                          onPressed: () => Scaffold.of(context).openDrawer(),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (leading != null) ...[
                        leading!,
                        const SizedBox(width: 16),
                      ],
                      Flexible(
                        child: Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: colors.ink,
                            fontFamily: 'Orbitron',
                            fontFamilyFallback: ['Tajawal'],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const TopBarBranchSwitcher(),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Right Side: Actions & User Info
                Flexible(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (actions != null) ...[
                          ...actions!,
                          const SizedBox(width: 12),
                        ] else ...[
                          const TopBarShiftIndicator(),
                          const SizedBox(width: 8),
                          const TopBarLoungeStatusToggle(),
                          const SizedBox(width: 8),
                          const TopBarAudioToggle(),
                          const SizedBox(width: 8),
                          const TopBarNotificationBell(),
                          const SizedBox(width: 12),
                        ],
                        const _ThemeModeButton(),
                      const ContextualKnowledgeButton(),
                        const TopBarUserProfile(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(_defaultHeight);
}

class _ThemeModeButton extends StatelessWidget {
  const _ThemeModeButton();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeModeController.instance,
      builder: (context, _) {
        final mode = ThemeModeController.instance.mode;
        final (icon, label) = switch (mode) {
          ThemeMode.system => (Icons.brightness_auto, 'System theme'),
          ThemeMode.light => (Icons.light_mode, 'Light theme'),
          ThemeMode.dark => (Icons.dark_mode, 'Dark theme'),
        };
        return IconButton(
          tooltip: label,
          onPressed: () => ThemeModeController.instance.cycle(),
          icon: Icon(icon),
        );
      },
    );
  }
}


