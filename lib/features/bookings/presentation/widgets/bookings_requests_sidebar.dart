import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:play_spot_dashboard/features/requests/presentation/client_requests_state.dart';
import 'package:play_spot_dashboard/features/requests/presentation/widgets/live_requests_feed.dart';

class BookingsRequestsSidebar extends StatelessWidget {
  final bool isDrawer;
  final VoidCallback? onCloseDrawer;

  const BookingsRequestsSidebar({
    super.key,
    this.isDrawer = false,
    this.onCloseDrawer,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    if (isDrawer) {
      return Drawer(
        backgroundColor: colors.surface,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16.r),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText.heading(
                      AppStrings.clientRequestsAndAlerts,
                      fontSize: 16.sp,
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close,
                        color: colors.inkSecondary,
                      ),
                      onPressed: onCloseDrawer,
                    ),
                  ],
                ),
              ),
              Divider(color: colors.border),
              const Expanded(child: RepaintBoundary(child: LiveRequestsFeed())),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.border),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(6.r),
                      decoration: BoxDecoration(
                        color: colors.warning.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        Icons.bolt_rounded,
                        color: colors.warning,
                        size: 18,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    AppText.subHeading(
                      AppStrings.clientRequestsAndAlerts,
                      fontSize: 13.sp,
                    ),
                  ],
                ),
                BlocSelector<ClientRequestsCubit, ClientRequestsState, int>(
                  selector: (state) => state.unreadCount,
                  builder: (context, unreadCount) {
                    if (unreadCount == 0) return const SizedBox.shrink();
                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: colors.warning,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        '$unreadCount',
                        style: TextStyle(
                          color: colors.onAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 11.sp,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Divider(color: colors.border, height: 1),
          const Expanded(child: RepaintBoundary(child: LiveRequestsFeed())),
        ],
      ),
    );
  }
}
