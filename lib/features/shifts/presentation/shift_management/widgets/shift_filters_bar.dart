import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text_field.dart';
import 'package:play_spot_dashboard/core/utils/debouncer.dart';

class ShiftFiltersBar extends StatefulWidget {
  final Function(String period, String status, String searchQuery)
  onFilterChanged;

  const ShiftFiltersBar({super.key, required this.onFilterChanged});

  @override
  State<ShiftFiltersBar> createState() => _ShiftFiltersBarState();
}

class _ShiftFiltersBarState extends State<ShiftFiltersBar> {
  String _selectedPeriod = 'all'; // 'today', 'week', 'month', 'all'
  String _selectedStatus =
      'all'; // 'all', 'open', 'closed', 'approved', 'unapproved'
  final TextEditingController _searchController = TextEditingController();
  final _searchDebouncer = Debouncer(delay: const Duration(milliseconds: 400));

  @override
  void dispose() {
    _searchDebouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _notifyParent() {
    widget.onFilterChanged(
      _selectedPeriod,
      _selectedStatus,
      _searchController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    return Container(
      padding: EdgeInsets.all(16.r),
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: colors.border),
        boxShadow: colors.cardShadow,
      ),
      child: Wrap(
        spacing: 16.w,
        runSpacing: 12.h,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // Period Selector Chips
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.body(
                AppStrings.periodFilter,
                fontSize: 11.sp,
                color: colors.inkSecondary,
              ),
              SizedBox(height: 6.h),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildPeriodChip(AppStrings.all, 'all'),
                    SizedBox(width: 6.w),
                    _buildPeriodChip(AppStrings.today, 'today'),
                    SizedBox(width: 6.w),
                    _buildPeriodChip(AppStrings.thisWeek, 'week'),
                    SizedBox(width: 6.w),
                    _buildPeriodChip(AppStrings.thisMonth, 'month'),
                  ],
                ),
              ),
            ],
          ),

          // Status Filter Dropdown
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.body(
                AppStrings.shiftStatusFilter,
                fontSize: 11.sp,
                color: colors.inkSecondary,
              ),
              SizedBox(height: 6.h),
              Container(
                height: 38.h,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: colors.surfaceSunken,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: colors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedStatus,
                    dropdownColor: colors.surface,
                    style: TextStyle(
                      color: colors.ink,
                      fontSize: 13.sp,
                      fontFamily: 'Tajawal',
                    ),
                    icon: Icon(
                      Icons.arrow_drop_down,
                      color: colors.inkSecondary,
                      size: 20.r,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text(AppStrings.allStatuses),
                      ),
                      DropdownMenuItem(
                        value: 'open',
                        child: Text(AppStrings.open),
                      ),
                      DropdownMenuItem(
                        value: 'closed',
                        child: Text(AppStrings.close),
                      ),
                      DropdownMenuItem(
                        value: 'approved',
                        child: Text(AppStrings.approved),
                      ),
                      DropdownMenuItem(
                        value: 'unapproved',
                        child: Text(AppStrings.unapproved),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedStatus = val);
                        _notifyParent();
                      }
                    },
                  ),
                ),
              ),
            ],
          ),

          // Search Field
          SizedBox(
            width: 220.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.body(
                  AppStrings.searchCashier,
                  fontSize: 11.sp,
                  color: colors.inkSecondary,
                ),
                SizedBox(height: 6.h),
                AppTextField(
                  controller: _searchController,
                  hintText: AppStrings.cashierNameHint,
                  prefixIcon: Icons.search,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 0.h,
                    horizontal: 10.w,
                  ),
                  onChanged: (_) => _searchDebouncer.run(_notifyParent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodChip(String label, String value) {
    final colors = PlaySpotColors.of(context);
    final bool isSelected = _selectedPeriod == value;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? colors.onAccent : colors.ink,
          fontSize: 12.sp,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      selected: isSelected,
      selectedColor: colors.accent,
      checkmarkColor: colors.onAccent,
      backgroundColor: colors.surfaceSunken,
      side: BorderSide(
        color: isSelected ? colors.accent : colors.border,
      ),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 0.h),
      onSelected: (selected) {
        if (selected) {
          setState(() => _selectedPeriod = value);
          _notifyParent();
        }
      },
    );
  }
}
