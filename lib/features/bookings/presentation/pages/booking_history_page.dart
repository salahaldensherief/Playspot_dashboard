import 'package:play_spot_dashboard/core/utils/operational_branch.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/layouts/dashboard_layout.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/art_core/widgets/data_table_widget.dart';
import 'package:play_spot_dashboard/art_core/widgets/status_badge.dart';
import 'package:play_spot_dashboard/core/responsive/app_breakpoints.dart';
import '../../domain/entities/booking.dart';
import '../cubit/booking_cubit.dart';
import '../cubit/booking_state.dart';

class BookingHistoryPage extends StatefulWidget {
  const BookingHistoryPage({super.key});

  @override
  State<BookingHistoryPage> createState() => _BookingHistoryPageState();
}

class _BookingHistoryPageState extends State<BookingHistoryPage> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingCubit>().startWatchingBookings(
        loungeId: context.operationalLoungeId(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return DashboardLayout(
      title: AppStrings.monthlyReports,
      activeRoute: 'Reports',
      child: BlocBuilder<BookingCubit, BookingState>(
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.bookings != current.bookings,
        builder: (context, state) {
          final monthlyBookings = state.bookings
              .where(
                (b) =>
                    b.date.month == _selectedDate.month &&
                    b.date.year == _selectedDate.year &&
                    b.status == BookingStatus.completed,
              )
              .toList();

          double totalRevenue = 0;
          for (var b in monthlyBookings) {
            totalRevenue += b.totalPrice;
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              SizedBox(height: 32.h),
              _buildStatsGrid(monthlyBookings.length, totalRevenue),
              SizedBox(height: 32.h),
              _buildHistoryTable(monthlyBookings),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isMobile = AppBreakpoints.isMobile(context);

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText.heading(
            DateFormat('MMMM yyyy').format(_selectedDate),
            fontSize: 22.sp,
          ),
          SizedBox(height: 4.h),
          AppText.body(AppStrings.selectMonth, fontSize: 13.sp),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            child: AppButton(
              text: AppStrings.selectMonth,
              icon: Icons.calendar_month,
              variant: AppButtonVariant.primary,
              onPressed: () => _selectDate(context),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText.heading(
              DateFormat('MMMM yyyy').format(_selectedDate),
              fontSize: 28.sp,
            ),
            AppText.body(AppStrings.selectMonth),
          ],
        ),
        AppButton(
          text: AppStrings.selectMonth,
          icon: Icons.calendar_month,
          variant: AppButtonVariant.primary,
          onPressed: () => _selectDate(context),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(int count, double revenue) {
    final isMobile = AppBreakpoints.isMobile(context);
    final colors = PlaySpotColors.of(context);

    if (isMobile) {
      return Column(
        children: [
          _buildStatCard(
            colors,
            AppStrings.totalBookings,
            count.toString(),
            Icons.confirmation_number_outlined,
            colors.accent,
          ),
          SizedBox(height: 12.h),
          _buildStatCard(
            colors,
            AppStrings.totalRevenue,
            "${revenue.toStringAsFixed(0)} ${AppStrings.egp}",
            Icons.payments_outlined,
            colors.success,
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            colors,
            AppStrings.totalBookings,
            count.toString(),
            Icons.confirmation_number_outlined,
            colors.accent,
          ),
        ),
        SizedBox(width: 20.w),
        Expanded(
          child: _buildStatCard(
            colors,
            AppStrings.totalRevenue,
            "${revenue.toStringAsFixed(0)} ${AppStrings.egp}",
            Icons.payments_outlined,
            colors.success,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    PlaySpotColors colors,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.border),
        boxShadow: colors.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 28.r),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.body(
                  label,
                  color: colors.inkSecondary,
                  overflow: TextOverflow.ellipsis,
                ),
                AppText.heading(value, fontSize: 24.sp, color: color),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTable(List<Booking> bookings) {
    final colors = PlaySpotColors.of(context);
    return DataTableWidget(
      mobileCardBuilder: (context, index) {
        final b = bookings[index];
        return Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colors.border),
            boxShadow: colors.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: 16,
                        color: colors.accent,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        b.userName ?? AppStrings.anonymous,
                        style: TextStyle(
                          color: colors.ink,
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ),
                  StatusBadge.success(AppStrings.completed),
                ],
              ),
              SizedBox(height: 8.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DateFormat('MMM dd, hh:mm a').format(b.date),
                    style: TextStyle(
                      color: colors.inkSecondary,
                      fontSize: 12.sp,
                    ),
                  ),
                  Text(
                    b.roomName,
                    style: TextStyle(
                      color: colors.inkSecondary,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
              Divider(color: colors.border, height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.totalPrice,
                    style: TextStyle(
                      color: colors.inkSecondary,
                      fontSize: 12.sp,
                    ),
                  ),
                  Text(
                    "${b.totalPrice} ${AppStrings.egp}",
                    style: TextStyle(
                      color: colors.accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      columns: [
        AppStrings.date,
        AppStrings.customerName,
        AppStrings.roomLabel,
        AppStrings.totalPrice,
        AppStrings.status,
      ],
      rows: bookings
          .map(
            (b) => DataRow(
              cells: [
                DataCell(AppText.body(DateFormat('MMM dd').format(b.date))),
                DataCell(AppText.body(b.userName ?? AppStrings.anonymous)),
                DataCell(AppText.body(b.roomName)),
                DataCell(
                  AppText.body(
                    "${b.totalPrice} ${AppStrings.egp}",
                    color: colors.accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                DataCell(StatusBadge.success(AppStrings.completed)),
              ],
            ),
          )
          .toList(),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }
}
