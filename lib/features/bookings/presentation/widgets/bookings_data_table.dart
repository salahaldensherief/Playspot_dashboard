import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/data_table_widget.dart';
import 'package:play_spot_dashboard/art_core/widgets/shimmer_loading.dart';
import 'package:play_spot_dashboard/art_core/widgets/status_badge.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import '../cubit/booking_cubit.dart';
import '../../domain/entities/booking.dart';
import '../cubit/booking_state.dart';
import 'booking_details_dialog.dart';

class BookingsDataTable extends StatefulWidget {
  final List<Booking>? filteredBookings;
  const BookingsDataTable({super.key, this.filteredBookings});

  @override
  State<BookingsDataTable> createState() => _BookingsDataTableState();
}

class _BookingsDataTableState extends State<BookingsDataTable> {
  int _currentPage = 0;
  final int _pageSize = 15;
  String _selectedStatusFilter = 'all';

  List<Booking> _applyStatusFilter(List<Booking> all) {
    if (_selectedStatusFilter == 'all') return all;
    return all
        .where((b) => b.status.toDbString() == _selectedStatusFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocBuilder<BookingCubit, BookingState>(
      builder: (context, state) {
        if (state.status == BookingStatusState.loading &&
            state.bookings.isEmpty) {
          return const TableShimmer(columns: 7);
        }

        final rawList = widget.filteredBookings ?? state.bookings;
        final filteredList = _applyStatusFilter(rawList);
        final totalCount = filteredList.length;
        final totalPages = (totalCount / _pageSize).ceil();

        final startIndex = _currentPage * _pageSize;
        final endIndex = (startIndex + _pageSize) > totalCount
            ? totalCount
            : startIndex + _pageSize;
        final pagedBookings = (startIndex < totalCount)
            ? filteredList.sublist(startIndex, endIndex)
            : <Booking>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Filter Bar
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('all', AppStrings.all),
                  _buildFilterChip('pending', AppStrings.pending),
                  _buildFilterChip('upcoming', AppStrings.upcoming),
                  _buildFilterChip('in_progress', AppStrings.inProgress),
                  _buildFilterChip('completed', AppStrings.completed),
                  _buildFilterChip('cancelled', AppStrings.cancelled),
                ],
              ),
            ),
            SizedBox(height: 16.h),

            // Data Table / Mobile Card ListView
            DataTableWidget(
              mobileCardBuilder: (ctx, index) {
                final b = pagedBookings[index];
                return _buildMobileBookingCard(ctx, b);
              },
              columns: [
                AppStrings.id,
                AppStrings.userLabel,
                AppStrings.roomLabel,
                AppStrings.gaming,
                AppStrings.schedule,
                AppStrings.status,
                AppStrings.actions,
              ],
              rows: pagedBookings
                  .map(
                    (b) => DataRow(
                      onSelectChanged: (_) => _showBookingDetails(context, b),
                      cells: [
                        DataCell(
                          AppText.body(
                            b.id.length >= 8 ? b.id.substring(0, 8) : b.id,
                            color: PlaySpotColors.of(context).ink,
                          ),
                        ),
                        DataCell(
                          AppText.body(
                            b.userName ??
                                '${AppStrings.userLabel} ${b.userId.length >= 5 ? b.userId.substring(0, 5) : b.userId}',
                            color: PlaySpotColors.of(context).ink,
                          ),
                        ),
                        DataCell(
                          AppText.body(
                            b.roomName,
                            color: PlaySpotColors.of(context).inkSecondary,
                          ),
                        ),
                        DataCell(
                          AppText.body(
                            AppStrings.gaming,
                            color: PlaySpotColors.of(context).inkSecondary,
                          ),
                        ),
                        DataCell(
                          AppText.body(
                            b.startTime,
                            color: PlaySpotColors.of(context).inkSecondary,
                          ),
                        ),
                        DataCell(_getStatusBadge(b)),
                        DataCell(_buildActions(context, b)),
                      ],
                    ),
                  )
                  .toList(),
            ),

            // Pagination Controls Footer
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: PlaySpotColors.of(context).surface,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: PlaySpotColors.of(context).border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    totalCount == 0
                        ? '0 - 0 / 0'
                        : '${startIndex + 1} - $endIndex / $totalCount',
                    style: TextStyle(
                      color: PlaySpotColors.of(context).inkSecondary,
                      fontSize: 13.sp,
                    ),
                  ),
                  Row(
                    children: [
                      AppButton(
                        text: AppStrings.back,
                        variant: AppButtonVariant.outlined,
                        fontSize: 12.sp,
                        height: 48.h,
                        onPressed: _currentPage > 0
                            ? () => setState(() => _currentPage--)
                            : null,
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        '${_currentPage + 1} / ${totalPages == 0 ? 1 : totalPages}',
                        style: TextStyle(
                          color: PlaySpotColors.of(context).ink,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.sp,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      AppButton(
                        text: AppStrings.next,
                        variant: AppButtonVariant.outlined,
                        fontSize: 12.sp,
                        height: 48.h,
                        onPressed: (_currentPage + 1) < totalPages
                            ? () => setState(() => _currentPage++)
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMobileBookingCard(BuildContext context, Booking booking) {
    final colors = PlaySpotColors.of(context);
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'booking_short_reference'.tr(
                  args: [
                    (booking.id.length >= 6
                            ? booking.id.substring(0, 6)
                            : booking.id)
                        .toString(),
                  ],
                ),
                style: TextStyle(
                  color: colors.accent,
                  fontWeight: FontWeight.bold,
                  fontSize: 13.sp,
                ),
              ),
              _getStatusBadge(booking),
            ],
          ),
          SizedBox(height: 8.h),

          Row(
            children: [
              Icon(Icons.person, color: colors.inkSecondary, size: 14.r),
              SizedBox(width: 6.w),
              Text(
                booking.userName ?? 'walk_in_customer'.tr(),
                style: TextStyle(
                  color: colors.ink,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),

          Row(
            children: [
              Icon(
                Icons.meeting_room,
                color: colors.inkSecondary,
                size: 14.r,
              ),
              SizedBox(width: 6.w),
              Text(
                booking.roomName,
                style: TextStyle(
                  color: colors.inkSecondary,
                  fontSize: 12.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Icon(
                Icons.access_time,
                color: colors.inkSecondary,
                size: 14.r,
              ),
              SizedBox(width: 4.w),
              Text(
                booking.startTime,
                style: TextStyle(
                  color: colors.inkSecondary,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppButton(
                text: 'details'.tr(),
                variant: AppButtonVariant.outlined,
                height: 48.h,
                icon: Icons.info_outline,
                onPressed: () => _showBookingDetails(context, booking),
              ),
              _buildActions(context, booking),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final colors = PlaySpotColors.of(context);
    final isSelected = _selectedStatusFilter == key;
    return Padding(
      padding: EdgeInsets.only(right: 8.w),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: colors.accent,
        backgroundColor: colors.surface,
        side: BorderSide(color: isSelected ? colors.accent : colors.border),
        labelStyle: TextStyle(
          color: isSelected ? colors.onAccent : colors.ink,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        ),
        onSelected: (selected) {
          if (selected) {
            setState(() {
              _selectedStatusFilter = key;
              _currentPage = 0; // Reset page on filter change
            });
          }
        },
      ),
    );
  }

  Widget _buildActions(BuildContext context, Booking booking) {
    final colors = PlaySpotColors.of(context);
    if (booking.status == BookingStatus.pending) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppButton(
            text: AppStrings.approve,
            variant: AppButtonVariant.primary,
            backgroundColor: colors.success,
            foregroundColor: colors.onAccent,
            icon: Icons.check_circle_outline_rounded,
            height: 48.h,
            onPressed: () =>
                context.read<BookingCubit>().approveBooking(booking.id),
          ),
          SizedBox(width: 8.w),
          AppButton(
            text: AppStrings.reject,
            variant: AppButtonVariant.outlined,
            foregroundColor: colors.danger,
            icon: Icons.cancel_outlined,
            height: 48.h,
            onPressed: () =>
                context.read<BookingCubit>().rejectBooking(booking.id),
          ),
        ],
      );
    }

    if (booking.status == BookingStatus.upcoming) {
      return booking.paymentStatus == PaymentStatus.paid
          ? Icon(Icons.check_circle, color: colors.success)
          : AppButton(
              text: AppStrings.approve,
              variant: AppButtonVariant.primary,
              backgroundColor: colors.success,
              foregroundColor: colors.onAccent,
              icon: Icons.check_circle_outline_rounded,
              height: 48.h,
              onPressed: () =>
                  context.read<BookingCubit>().approveBooking(booking.id),
            );
    }

    if (booking.status == BookingStatus.completed) {
      return Icon(Icons.verified, color: colors.success);
    }

    return const SizedBox.shrink();
  }

  void _showBookingDetails(BuildContext context, Booking booking) {
    BookingDetailsDialog.show(
      context,
      booking: booking,
      onCancel: () => context.read<BookingCubit>().rejectBooking(booking.id),
    );
  }

  Widget _getStatusBadge(Booking b) {
    if (b.isCancelledByClient) {
      return StatusBadge.danger(AppStrings.cancelledByClientAfterApproval);
    }
    final status = b.status.toDbString();
    switch (status) {
      case 'pending':
        return StatusBadge.warning(AppStrings.pending);
      case 'upcoming':
        return StatusBadge.info(AppStrings.upcoming);
      case 'in_progress':
        return StatusBadge.success(AppStrings.inProgress);
      case 'completed':
        return StatusBadge.success(AppStrings.completed);
      case 'cancelled':
        return StatusBadge.danger(AppStrings.cancelled);
      default:
        return StatusBadge.info(status);
    }
  }
}
