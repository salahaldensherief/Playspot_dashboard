import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/core/router/router_keys.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:play_spot_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:play_spot_dashboard/features/requests/presentation/client_requests_state.dart';
import 'activity_item.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';

class RecentActivityCard extends StatelessWidget {
  const RecentActivityCard({super.key, this.isSuperAdmin = false});
  final bool isSuperAdmin;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientRequestsCubit, ClientRequestsState>(
      buildWhen: (prev, curr) => prev.requests != curr.requests,
      builder: (context, requestsState) {
        return BlocBuilder<BookingCubit, BookingState>(
          buildWhen: (prev, curr) => prev.bookings != curr.bookings,
          builder: (context, bookingState) {
            final colors = PlaySpotColors.of(context);
            final requests = isSuperAdmin
                ? requestsState.requests.take(0)
                : requestsState.requests;
            final bookings = bookingState.bookings;

            final activityWidgets = <Widget>[];

            // 1. Add recent client requests
            for (final req in requests.take(3)) {
              activityWidgets.add(
                ActivityItem(
                  user: (req.userName != null && req.userName!.isNotEmpty)
                      ? req.userName!
                      : AppStrings.userLabel,
                  action:
                      context.locale.languageCode == 'ar' &&
                          req.titleAr.isNotEmpty
                      ? req.titleAr
                      : req.titleEn.isNotEmpty
                      ? req.titleEn
                      : AppStrings.userLabel,
                  target: (req.roomName != null && req.roomName!.isNotEmpty)
                      ? req.roomName!
                      : AppStrings.rooms,
                  time: AppStrings.active,
                  icon: req.isCanteenOrder
                      ? Icons.fastfood_outlined
                      : Icons.notifications_active_outlined,
                  iconColor: colors.warning,
                ),
              );
            }

            // 2. Add recent bookings
            for (final b in bookings.take(3)) {
              activityWidgets.add(
                ActivityItem(
                  user: (b.userName != null && b.userName!.isNotEmpty)
                      ? b.userName!
                      : AppStrings.userLabel,
                  action: AppStrings.bookingDetails,
                  target: b.roomName.isNotEmpty ? b.roomName : AppStrings.rooms,
                  time: b.status == BookingStatus.rejected
                      ? AppStrings.requestRejected
                      : b.status.toDbString().tr(),
                  icon: Icons.event_available_outlined,
                  iconColor: colors.accent,
                ),
              );
            }

            return Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: AppText.heading(
                          AppStrings.recentActivity,
                          fontSize: 18.sp,
                          maxLines: 1,
                        ),
                      ),
                      if (!isSuperAdmin)
                        AppButton(
                          text: AppStrings.viewAll,
                          variant: AppButtonVariant.text,
                          onPressed: () =>
                              context.push(RouterKeys.loungeAdminLiveOps),
                        ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  if (activityWidgets.isNotEmpty)
                    ...activityWidgets
                  else ...[
                    SizedBox(height: 24.h),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history_toggle_off_outlined,
                            size: 40.r,
                            color: colors.inkMuted,
                          ),
                          SizedBox(height: 12.h),
                          AppText.body(
                            AppStrings.noResultsMatching.replaceFirst(
                              "\"{}\"",
                              "",
                            ),
                            color: colors.inkSecondary,
                            fontSize: 13.sp,
                          ),
                          SizedBox(height: 12.h),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }
}
