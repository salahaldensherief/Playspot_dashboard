import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/play_spot_theme.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../../art_core/widgets/app_text_field.dart';

class AuditFiltersBar extends StatefulWidget {
  final String? selectedEntityType;
  final String? selectedSeverity;
  final String? selectedUserId;
  final String? searchBookingId;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isExporting;
  final Function({
    String? entityType,
    String? severity,
    String? userId,
    String? bookingId,
    DateTime? startDate,
    DateTime? endDate,
  })
  onFilterChanged;
  final VoidCallback onReset;
  final VoidCallback onExportCsv;

  const AuditFiltersBar({
    super.key,
    this.selectedEntityType,
    this.selectedSeverity,
    this.selectedUserId,
    this.searchBookingId,
    this.startDate,
    this.endDate,
    required this.isExporting,
    required this.onFilterChanged,
    required this.onReset,
    required this.onExportCsv,
  });

  @override
  State<AuditFiltersBar> createState() => _AuditFiltersBarState();
}

class _AuditFiltersBarState extends State<AuditFiltersBar> {
  late TextEditingController _bookingIdController;
  late TextEditingController _userController;

  @override
  void initState() {
    super.initState();
    _bookingIdController = TextEditingController(
      text: widget.searchBookingId ?? '',
    );
    _userController = TextEditingController(text: widget.selectedUserId ?? '');
  }

  @override
  void didUpdateWidget(covariant AuditFiltersBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchBookingId != widget.searchBookingId &&
        _bookingIdController.text != (widget.searchBookingId ?? '')) {
      _bookingIdController.text = widget.searchBookingId ?? '';
    }
    if (oldWidget.selectedUserId != widget.selectedUserId &&
        _userController.text != (widget.selectedUserId ?? '')) {
      _userController.text = widget.selectedUserId ?? '';
    }
  }

  @override
  void dispose() {
    _bookingIdController.dispose();
    _userController.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: now,
      initialDateRange: widget.startDate != null && widget.endDate != null
          ? DateTimeRange(start: widget.startDate!, end: widget.endDate!)
          : null,
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(context),
          child: child!,
        );
      },
    );

    if (mounted && picked != null) {
      widget.onFilterChanged(
        entityType: widget.selectedEntityType,
        severity: widget.selectedSeverity,
        userId: widget.selectedUserId,
        bookingId: widget.searchBookingId,
        startDate: picked.start,
        endDate: DateTime(
          picked.end.year,
          picked.end.month,
          picked.end.day + 1,
        ).subtract(const Duration(microseconds: 1)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = PlaySpotColors.of(context);
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.border),
        boxShadow: colors.cardShadow,
      ),
      child: Wrap(
        spacing: 12.w,
        runSpacing: 12.h,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // Search Booking ID
          SizedBox(
            width: 180.w,
            child: AppTextField(
              controller: _bookingIdController,
              hintText: AppStrings.searchBookingId,
              fontSize: 12.sp,
              prefixIcon: Icons.search_rounded,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 10.w,
                vertical: 8.h,
              ),
              onFieldSubmitted: (val) {
                widget.onFilterChanged(
                  bookingId: val.trim().isEmpty ? null : val.trim(),
                  entityType: widget.selectedEntityType,
                  severity: widget.selectedSeverity,
                  userId: widget.selectedUserId,
                  startDate: widget.startDate,
                  endDate: widget.endDate,
                );
              },
            ),
          ),

          // Search User
          SizedBox(
            width: 160.w,
            child: AppTextField(
              controller: _userController,
              hintText: AppStrings.searchUser,
              fontSize: 12.sp,
              prefixIcon: Icons.person_search_rounded,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 10.w,
                vertical: 8.h,
              ),
              onFieldSubmitted: (val) {
                widget.onFilterChanged(
                  userId: val.trim().isEmpty ? null : val.trim(),
                  entityType: widget.selectedEntityType,
                  severity: widget.selectedSeverity,
                  bookingId: widget.searchBookingId,
                  startDate: widget.startDate,
                  endDate: widget.endDate,
                );
              },
            ),
          ),

          // Entity Type Filter
          DropdownButtonHideUnderline(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: colors.surfaceSunken,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: colors.border),
              ),
              child: DropdownButton<String>(
                value: widget.selectedEntityType ?? 'all',
                dropdownColor: colors.surface,
                iconEnabledColor: colors.inkSecondary,
                style: TextStyle(
                  color: colors.ink,
                  fontSize: 12.sp,
                  fontFamily: 'Tajawal',
                ),
                items: [
                  DropdownMenuItem(
                    value: 'all',
                    child: Text(AppStrings.allEntities),
                  ),
                  DropdownMenuItem(
                    value: 'booking',
                    child: Text(AppStrings.bookingEntity),
                  ),
                  DropdownMenuItem(
                    value: 'shift',
                    child: Text(AppStrings.shiftEntity),
                  ),
                  DropdownMenuItem(
                    value: 'room',
                    child: Text(AppStrings.roomEntity),
                  ),
                  DropdownMenuItem(
                    value: 'payout',
                    child: Text('payout_entity'.tr()),
                  ),
                  DropdownMenuItem(
                    value: 'tournament',
                    child: Text('tournament_entity'.tr()),
                  ),
                  DropdownMenuItem(
                    value: 'system',
                    child: Text(AppStrings.systemEntity),
                  ),
                  DropdownMenuItem(
                    value: 'lounge',
                    child: Text(AppStrings.loungeEntity),
                  ),
                  DropdownMenuItem(
                    value: 'user',
                    child: Text(AppStrings.userEntity),
                  ),
                ],
                onChanged: (val) {
                  widget.onFilterChanged(
                    entityType: val == 'all' ? null : val,
                    severity: widget.selectedSeverity,
                    userId: widget.selectedUserId,
                    bookingId: widget.searchBookingId,
                    startDate: widget.startDate,
                    endDate: widget.endDate,
                  );
                },
              ),
            ),
          ),

          // Severity Filter
          DropdownButtonHideUnderline(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: colors.surfaceSunken,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: colors.border),
              ),
              child: DropdownButton<String>(
                value: widget.selectedSeverity ?? 'all',
                dropdownColor: colors.surface,
                iconEnabledColor: colors.inkSecondary,
                style: TextStyle(
                  color: colors.ink,
                  fontSize: 12.sp,
                  fontFamily: 'Tajawal',
                ),
                items: [
                  DropdownMenuItem(
                    value: 'all',
                    child: Text(AppStrings.allSeverities),
                  ),
                  DropdownMenuItem(
                    value: 'critical',
                    child: Text(AppStrings.severityCritical),
                  ),
                  DropdownMenuItem(
                    value: 'warning',
                    child: Text(AppStrings.severityWarning),
                  ),
                  DropdownMenuItem(
                    value: 'info',
                    child: Text(AppStrings.severityInfo),
                  ),
                ],
                onChanged: (val) {
                  widget.onFilterChanged(
                    severity: val == 'all' ? null : val,
                    entityType: widget.selectedEntityType,
                    userId: widget.selectedUserId,
                    bookingId: widget.searchBookingId,
                    startDate: widget.startDate,
                    endDate: widget.endDate,
                  );
                },
              ),
            ),
          ),

          // Period Date Range Picker
          AppButton(
            text: (widget.startDate != null && widget.endDate != null)
                ? '${widget.startDate?.day}/${widget.startDate?.month} - ${widget.endDate?.day}/${widget.endDate?.month}'
                : AppStrings.period,
            icon: Icons.date_range_rounded,
            variant: AppButtonVariant.outlined,
            foregroundColor: colors.ink,
            backgroundColor: colors.surfaceSunken,
            height: 38.h,
            fontSize: 12.sp,
            onPressed: () => _pickDateRange(context),
          ),

          // Reset Filters Button
          IconButton(
            icon: Icon(
              Icons.restart_alt_rounded,
              color: colors.inkSecondary,
              size: 20.r,
            ),
            tooltip: AppStrings.resetFilters,
            onPressed: () {
              _bookingIdController.clear();
              _userController.clear();
              widget.onReset();
            },
          ),

          // Export CSV Button
          AppButton(
            text: widget.isExporting
                ? AppStrings.exportingCsv
                : AppStrings.exportCsv,
            icon: Icons.file_download_outlined,
            isLoading: widget.isExporting,
            variant: AppButtonVariant.outlined,
            onPressed: widget.isExporting ? null : widget.onExportCsv,
          ),
        ],
      ),
    );
  }
}
