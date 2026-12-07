import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_dialog.dart';
import 'package:play_spot_dashboard/core/utils/operational_branch.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:play_spot_dashboard/core/di/di.dart';
import 'package:play_spot_dashboard/features/rooms/domain/repositories/room_repository.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_activity_pricing.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_activity_pricing_cubit.dart';

class OpenTimeSessionDialog extends StatefulWidget {
  final RoomEntity room;

  const OpenTimeSessionDialog({super.key, required this.room});

  @override
  State<OpenTimeSessionDialog> createState() => _OpenTimeSessionDialogState();
}

class _OpenTimeSessionDialogState extends State<OpenTimeSessionDialog> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String _playMode = 'single';
  bool _isSubmitting = false;
  String? _activityId;
  late final RoomActivityPricingCubit _pricing;
  late final BranchOperationGuard _guard;

  String _activityLabel(RoomActivityRate activity) {
    final base = _playMode == 'multi'
        ? activity.multiRate ?? activity.singleRate
        : activity.singleRate;
    final rate = switch (widget.room.openTimePricingMode) {
      'custom_hourly' => widget.room.openTimeCustomHourlyRate ?? base,
      'hourly_plus_percentage' =>
        base == null ? null : base * widget.room.openTimePriceMultiplier,
      _ => base,
    };
    return rate == null
        ? activity.label
        : '${activity.label} · ${rate.toStringAsFixed(2)} ${AppStrings.egp}';
  }

  @override
  void initState() {
    super.initState();
    _guard = BranchOperationGuard.capture(context, widget.room.loungeId);
    _pricing = RoomActivityPricingCubit(
      sl<RoomRepository>(),
      widget.room.id,
      canAccess: () => _guard.allows('sessions_control'),
    )..load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _pricing.close();
    super.dispose();
  }

  Future<void> _start() async {
    if (_isSubmitting ||
        !_guard.allows('sessions_control') ||
        _pricing.state.busy ||
        _pricing.state.error != null) {
      return;
    }

    final allowOpenTime =
        context.operationalLounge(watch: false)?.allowOpenTimeSessions ?? false;
    if (!allowOpenTime) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.openTimeDisabledByPolicy),
          backgroundColor: PlaySpotColors.of(context).danger,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final bookingCubit = context.read<BookingCubit>();
    final roomCubit = context.read<RoomCubit>();
    final result = await bookingCubit.startOpenTimeSession(
      roomId: widget.room.id,
      customerName: _nameController.text.trim(),
      customerPhone: _phoneController.text.trim(),
      playMode: _playMode,
      activityId: _activityId,
      rateRevision: _activityId == null
          ? null
          : _pricing.state.pricing?.revision,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result == null) {
      final message =
          bookingCubit.state.errorMessage ?? AppStrings.failedToStartOpenTime;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: PlaySpotColors.of(context).danger,
        ),
      );
      return;
    }

    roomCubit.watchRooms(widget.room.loungeId, forceRefresh: true);
    Navigator.pop(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(AppStrings.openTimeStartedSuccess)));
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    context.watch<PermissionsCubit>();
    if (!_guard.allows('sessions_control')) {
      return AlertDialog(content: Text(AppStrings.unauthorizedAccessMsg));
    }
    final room = widget.room;

    return BlocBuilder<RoomActivityPricingCubit, RoomActivityPricingState>(
      bloc: _pricing,
      builder: (context, pricingState) => AppDialog(
        title:
            '${AppStrings.startOpenTime} - ${room.nameAr.isNotEmpty ? room.nameAr : room.nameEn}',
        icon: Icons.timer_outlined,
        width: 460.w,
        actions: [
          AppButton(
            text: AppStrings.cancel,
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.pop(context),
          ),
          SizedBox(width: 12.w),
          AppButton(
            text: AppStrings.startOpenTime,
            icon: Icons.play_arrow_rounded,
            isLoading: _isSubmitting,
            onPressed:
                _isSubmitting || pricingState.busy || pricingState.error != null
                ? null
                : _start,
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              style: TextStyle(color: PlaySpotColors.of(context).ink),
              decoration: InputDecoration(
                labelText: AppStrings.customerNameOptional,
                filled: true,
                fillColor: PlaySpotColors.of(context).surfaceSunken,
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: TextStyle(color: PlaySpotColors.of(context).ink),
              decoration: InputDecoration(
                labelText: AppStrings.customerPhoneOptional,
                filled: true,
                fillColor: PlaySpotColors.of(context).surfaceSunken,
              ),
            ),
            SizedBox(height: 14.h),
            if (pricingState.busy)
              const LinearProgressIndicator()
            else if (pricingState.error != null)
              TextButton.icon(
                onPressed: _pricing.load,
                icon: const Icon(Icons.refresh),
                label: Text(pricingState.error!.tr()),
              )
            else if (pricingState.pricing?.activities.isNotEmpty == true) ...[
              DropdownButtonFormField<String>(
                initialValue: _activityId ?? '',
                isExpanded: true,
                decoration: InputDecoration(labelText: 'room_activities'.tr()),
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text('normal_room_booking'.tr()),
                  ),
                  for (final a in pricingState.pricing!.activities.where(
                    (a) => a.enabled,
                  ))
                    DropdownMenuItem(
                      value: a.id,
                      child: Text(
                        _activityLabel(a),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: _isSubmitting
                    ? null
                    : (value) => setState(
                        () => _activityId = value == '' ? null : value,
                      ),
              ),
              if (_activityId != null)
                Text('activity_open_time_rate_notice'.tr()),
              TextButton.icon(
                onPressed: _isSubmitting
                    ? null
                    : () {
                        setState(() => _activityId = null);
                        _pricing.load();
                      },
                icon: const Icon(Icons.refresh),
                label: Text('activity_refresh_rates'.tr()),
              ),
              SizedBox(height: 12.h),
            ],
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'single', label: Text(AppStrings.single)),
                ButtonSegment(value: 'multi', label: Text(AppStrings.multi)),
              ],
              selected: {_playMode},
              onSelectionChanged: _isSubmitting
                  ? null
                  : (values) {
                      setState(() => _playMode = values.first);
                    },
            ),
            SizedBox(height: 12.h),
            Text(
              AppStrings.openTimeDialogNotice,
              style: TextStyle(
                color: PlaySpotColors.of(context).inkSecondary,
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
