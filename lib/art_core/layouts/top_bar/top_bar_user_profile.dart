import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_avatar.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_state.dart';

class TopBarUserProfile extends StatelessWidget {
  const TopBarUserProfile({super.key});

  Widget _buildAvatar(PlaySpotColors colors, String? url) {
    return AppAvatar(
      radius: 18,
      imageUrl: url,
      backgroundColor: colors.purpleSoft,
      fallback: Icon(Icons.person, color: colors.purple, size: 20),
    );
  }

  Widget _buildDefaultAvatar(PlaySpotColors colors) {
    return CircleAvatar(
      radius: 18,
      backgroundColor: colors.purple,
      child: Icon(Icons.person, color: colors.onAccent, size: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // Localized labels also change without a Cubit emission.
    final colors = PlaySpotColors.of(context);
    return BlocBuilder<LoginCubit, LoginState>(
      buildWhen: (prev, curr) => prev.user != curr.user,
      builder: (context, state) {
        context.locale;
        final user = state.user;
        if (user == null) return _buildDefaultAvatar(colors);

        final bool isMobile = MediaQuery.sizeOf(context).width < 600;

        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (!isMobile) ...[
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    user.name,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(
                      color: colors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.isSuperAdmin
                        ? AppStrings.superAdmin
                        : (user.isLoungeOwner
                              ? AppStrings.loungeOwnerLabel
                              : (user.isCashier
                                    ? AppStrings.cashierLabel
                                    : AppStrings.loungeManager)),
                    style: TextStyle(
                      color: colors.purple,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
            ],
            _buildAvatar(colors, user.avatarUrl),
          ],
        );
      },
    );
  }
}
