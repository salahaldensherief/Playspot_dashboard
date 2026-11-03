import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_colors.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/room_occupancy_card.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_state.dart';
import 'session_clock_host.dart';
import 'room_cards_layout.dart';

/// Live Room & Station Occupancy Grid Component for Live Operations.
/// Clarifies empty vs occupied rooms with real-time countdown timers, customer info, and quick booking actions.
class RoomOccupancyGrid extends StatefulWidget {
  final String loungeId;

  const RoomOccupancyGrid({super.key, required this.loungeId});

  @override
  State<RoomOccupancyGrid> createState() => _RoomOccupancyGridState();
}

class _RoomOccupancyGridState extends State<RoomOccupancyGrid> {
  String _filterType = 'all'; // 'all', 'available', 'occupied'

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.loungeId.isNotEmpty) {
        context.read<RoomCubit>().watchRooms(widget.loungeId);
      }
    });
  }

  @override
  void didUpdateWidget(covariant RoomOccupancyGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.loungeId != oldWidget.loungeId) {
      context.read<RoomCubit>().watchRooms(widget.loungeId);
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return SessionClockHost(
      child: BlocBuilder<RoomCubit, RoomState>(
        buildWhen: (prev, curr) =>
            prev.rooms != curr.rooms || prev.status != curr.status,
        builder: (context, roomState) {
          return BlocBuilder<BookingCubit, BookingState>(
            buildWhen: (prev, curr) =>
                prev.bookings != curr.bookings || prev.status != curr.status,
            builder: (context, bookingState) {
              final rooms = roomState.rooms
                  .where((room) => room.loungeId == widget.loungeId)
                  .toList();
              final isStale =
                  roomState.status == RoomStatus.failure ||
                  bookingState.status == BookingStatusState.failure;
              final isRefreshing =
                  roomState.status == RoomStatus.loading ||
                  bookingState.status == BookingStatusState.loading ||
                  bookingState.status == BookingStatusState.initial;
              void retry() {
                if (roomState.status == RoomStatus.failure) {
                  context.read<RoomCubit>().watchRooms(
                    widget.loungeId,
                    forceRefresh: true,
                  );
                }
                if (bookingState.status == BookingStatusState.failure) {
                  context.read<BookingCubit>().startWatchingBookings(
                    loungeId: widget.loungeId,
                    forceRefresh: true,
                  );
                }
              }

              if (rooms.isEmpty) {
                if (roomState.status == RoomStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (roomState.status == RoomStatus.failure) {
                  return TextButton.icon(
                    onPressed: retry,
                    icon: const Icon(Icons.refresh),
                    label: Text('retry'.tr()),
                  );
                }
                return const SizedBox.shrink();
              }

              final activeBookings = bookingState.bookings
                  .where((b) => b.isBookingActive())
                  .toList();

              // Calculate Counts
              int occupiedCount = 0;
              int availableCount = 0;
              int maintenanceCount = 0;

              for (final room in rooms) {
                if (room.status == RoomStatusEnum.maintenance) {
                  maintenanceCount++;
                } else {
                  final isOccupied =
                      room.status == RoomStatusEnum.occupied ||
                      activeBookings.any((b) => b.roomId == room.id);
                  if (isOccupied) {
                    occupiedCount++;
                  } else {
                    availableCount++;
                  }
                }
              }

              // Filter rooms
              final displayedRooms = rooms.where((room) {
                final isOccupied =
                    room.status == RoomStatusEnum.occupied ||
                    activeBookings.any((b) => b.roomId == room.id);
                if (_filterType == 'available') {
                  return !isOccupied &&
                      room.status != RoomStatusEnum.maintenance;
                } else if (_filterType == 'occupied') {
                  return isOccupied;
                } else if (_filterType == 'maintenance') {
                  return room.status == RoomStatusEnum.maintenance;
                }
                return true;
              }).toList();

              final isNarrow = MediaQuery.sizeOf(context).width < 800;

              final titleWidget = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isStale)
                    TextButton.icon(
                      onPressed: retry,
                      icon: const Icon(Icons.refresh),
                      label: Text('retry'.tr()),
                    ),
                  Icon(
                    Icons.meeting_room_outlined,
                    color: AppColors.neonBlue,
                    size: 20.r,
                  ),
                  SizedBox(width: 8.w),
                  AppText.heading(AppStrings.roomUtilization, fontSize: 15.sp),
                ],
              );

              final filterChipsBar = SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _buildFilterChip(
                      label: '${AppStrings.viewAll} (${rooms.length})',
                      value: 'all',
                      color: AppColors.neonBlue,
                    ),
                    SizedBox(width: 8.w),
                    _buildFilterChip(
                      label: 'available_rooms_count'.tr(
                        args: [(availableCount).toString()],
                      ),
                      value: 'available',
                      color: AppColors.success,
                    ),
                    SizedBox(width: 8.w),
                    _buildFilterChip(
                      label: 'occupied_rooms_count'.tr(
                        args: [(occupiedCount).toString()],
                      ),
                      value: 'occupied',
                      color: AppColors.danger,
                    ),
                    if (maintenanceCount > 0) ...[
                      SizedBox(width: 8.w),
                      _buildFilterChip(
                        label: 'maintenance_rooms_count'.tr(
                          args: [(maintenanceCount).toString()],
                        ),
                        value: 'maintenance',
                        color: AppColors.warning,
                      ),
                    ],
                  ],
                ),
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header & Filter Badges (Responsive)
                  if (isNarrow) ...[
                    titleWidget,
                    SizedBox(height: 10.h),
                    filterChipsBar,
                  ] else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        titleWidget,
                        Flexible(child: filterChipsBar),
                      ],
                    ),
                  ],
                  SizedBox(height: 14.h),

                  // Rooms Grid / Wrap
                  RoomCardsLayout(
                    count: displayedRooms.length,
                    itemBuilder: (index, width) {
                      final room = displayedRooms[index];
                      final activeBooking = activeBookings
                          .where((b) => b.roomId == room.id)
                          .firstOrNull;
                      return RoomOccupancyCard(
                        key: ValueKey('room_card_${room.id}'),
                        room: room,
                        activeBooking: activeBooking,
                        loungeId: widget.loungeId,
                        width: width,
                        isStale: isStale,
                        isRefreshing: isRefreshing,
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String value,
    required Color color,
  }) {
    final isSelected = _filterType == value;
    return InkWell(
      onTap: () => setState(() => _filterType = value),
      borderRadius: BorderRadius.circular(20.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.2)
              : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected ? color : AppColors.borderDefault,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? color : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
