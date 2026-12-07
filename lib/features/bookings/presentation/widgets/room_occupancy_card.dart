import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/room_occupancy_active_section.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/room_occupancy_available_section.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/room_occupancy_walk_in_section.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'room_equipment_artwork.dart';

class RoomOccupancyCard extends StatelessWidget {
  final RoomEntity room;
  final Booking? activeBooking;
  final String loungeId;
  final double width;
  final bool isStale;
  final bool isRefreshing;

  const RoomOccupancyCard({
    super.key,
    required this.room,
    this.activeBooking,
    required this.loungeId,
    this.width = 320,
    this.isStale = false,
    this.isRefreshing = false,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    final activeBooking = this.activeBooking;
    final isOccupiedByApp =
        activeBooking != null && activeBooking.isBookingActive();
    final isOccupiedByWalkIn =
        room.status == RoomStatusEnum.occupied && !isOccupiedByApp;
    final isOccupied = isOccupiedByApp || isOccupiedByWalkIn;
    final isMaintenance = room.status == RoomStatusEnum.maintenance;
    final unavailable = !room.isAvailable && !isOccupied;

    Color borderColor = colors.border;
    Color statusColor = colors.success;
    Color statusBg = colors.successSoft;
    String statusText = 'room_available'.tr();

    if (isMaintenance || unavailable) {
      borderColor = colors.warning.withValues(alpha: 0.45);
      statusColor = colors.warning;
      statusBg = colors.warningSoft;
      statusText = isMaintenance
          ? 'room_maintenance'.tr()
          : 'equipment_unavailable'.tr();
    } else if (isOccupied) {
      borderColor = colors.danger.withValues(alpha: 0.55);
      statusColor = colors.danger;
      statusBg = colors.dangerSoft;
      statusText = 'room_occupied'.tr();
    }

    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: borderColor, width: isOccupied ? 1.5 : 1.0),
        boxShadow: [
          BoxShadow(
            color: isOccupied
                ? colors.danger.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: colors.isDark ? 0.15 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ExcludeFocus(
        excluding: isStale || isRefreshing,
        child: IgnorePointer(
          ignoring: isStale || isRefreshing,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isRefreshing) const LinearProgressIndicator(minHeight: 2),
                  if (isStale)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'cashier.loadFailed'.tr(),
                        style: TextStyle(color: colors.warning),
                      ),
                    ),
                  // Header Row: Room Name & Status Badge
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                room.isOpenArea
                                    ? Icons.grid_view_rounded
                                    : Icons.sports_esports_rounded,
                                size: 18,
                                color: isOccupied
                                    ? colors.danger
                                    : colors.accent,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: AppText.subHeading(
                                  context.locale.languageCode == 'ar'
                                      ? (room.nameAr.isNotEmpty
                                            ? room.nameAr
                                            : room.nameEn)
                                      : (room.nameEn.isNotEmpty
                                            ? room.nameEn
                                            : room.nameAr),
                                  fontSize: 15,
                                  color: colors.ink,
                                  maxLines: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: statusColor.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isMaintenance || unavailable
                                    ? Icons.build_outlined
                                    : isOccupied
                                    ? Icons.sports_esports
                                    : Icons.check_circle_outline,
                                size: 14,
                                color: statusColor,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                statusText,
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  RoomEquipmentHero(
                    room: room,
                    accent: statusColor,
                    booking: isOccupiedByApp ? activeBooking : null,
                  ),
                  const SizedBox(height: 8),

                  // Specs Subtitle Bar
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      AppText.body(
                        '${room.capacity} ${AppStrings.persons}',
                        fontSize: 10.sp,
                        color: colors.inkMuted,
                      ),
                      if (room.requiresControllers)
                        AppText.body(
                          '${room.controllersCount} ${AppStrings.controllers}',
                          fontSize: 10.sp,
                          color: colors.inkMuted,
                        ),
                      if (room.requiresScreen &&
                          room.screenSize.isNotEmpty) ...[
                        SizedBox(width: 8.w),
                        AppText.body(
                          '•',
                          fontSize: 10.sp,
                          color: colors.inkMuted,
                        ),
                        SizedBox(width: 8.w),
                        AppText.body(
                          room.screenSize,
                          fontSize: 10.sp,
                          color: colors.accent,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Body Content: App Booking vs Walk-In vs Maintenance vs Available
                ],
              ),
              _body(
                context,
                isOccupiedByApp,
                isOccupiedByWalkIn,
                isMaintenance,
                unavailable,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    bool isOccupiedByApp,
    bool isOccupiedByWalkIn,
    bool isMaintenance,
    bool unavailable,
  ) {
    if (isOccupiedByApp) {
      return RoomOccupancyActiveSection(
        activeBooking: activeBooking!,
        room: room,
      );
    }
    if (isOccupiedByWalkIn) {
      return RoomOccupancyWalkInSection(room: room);
    }
    if (isMaintenance) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: _buildMaintenanceContent(context),
      );
    }
    if (unavailable) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: Text('equipment_unavailable'.tr()),
      );
    }
    return RoomOccupancyAvailableSection(room: room, loungeId: loungeId);
  }

  Widget _buildMaintenanceContent(BuildContext context) {
    final colors = PlaySpotColors.of(context);
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: colors.warningSoft,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Icon(Icons.build_outlined, color: colors.warning, size: 16.r),
          SizedBox(width: 8.w),
          Expanded(
            child: AppText.body(
              'station_under_maintenance'.tr(),
              fontSize: 11.sp,
              color: colors.warning,
            ),
          ),
        ],
      ),
    );
  }
}
