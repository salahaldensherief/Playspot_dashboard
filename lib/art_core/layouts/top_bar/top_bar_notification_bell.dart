import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/core/router/router_keys.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:play_spot_dashboard/features/requests/presentation/client_requests_state.dart';

class TopBarNotificationBell extends StatelessWidget {
  const TopBarNotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Localized labels also change without a Cubit emission.
    final colors = PlaySpotColors.of(context);
    final user = context.read<LoginCubit>().state.user;
    if (user == null || user.isSuperAdmin) {
      return const SizedBox.shrink();
    }

    return BlocBuilder<ClientRequestsCubit, ClientRequestsState>(
      buildWhen: (prev, curr) =>
          prev.requests != curr.requests || prev.status != curr.status,
      builder: (context, state) {
        final pendingCount = state.requests.where((r) => !r.isAttended).length;

        return Tooltip(
          message: pendingCount > 0
              ? '$pendingCount ${AppStrings.pendingRequests}'
              : AppStrings.noNotifications,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.go(RouterKeys.loungeAdminLiveOps),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    Icons.notifications_outlined,
                    color: colors.inkSecondary,
                    size: 24,
                  ),
                  if (pendingCount > 0)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: colors.danger,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '$pendingCount',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.onAccent,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
