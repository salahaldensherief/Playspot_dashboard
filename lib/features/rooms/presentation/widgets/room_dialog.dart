import 'package:flutter/material.dart';
import '../../../audit/presentation/widgets/audit_timeline.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_colors.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_multi_image_picker.dart';
import 'package:play_spot_dashboard/art_core/widgets/custom_dropdown.dart';
import 'package:play_spot_dashboard/core/di/di.dart';
import 'package:play_spot_dashboard/core/services/storage_service.dart';
import 'package:uuid/uuid.dart';
import '../../../categories/presentation/categories/category_cubit.dart';
import '../../domain/entities/room_entity.dart';
import '../../domain/entities/room_space_type.dart';
import '../cubit/room_cubit.dart';
import '../cubit/room_state.dart';
import 'room_basic_info_form.dart';
import 'room_features_section.dart';
import 'room_specs_form.dart';
import 'room_activity_selector.dart';
import 'room_resource_type.dart';
import 'room_activity_pricing_dialog.dart';
import '../cubit/room_activity_pricing_cubit.dart';
import '../../domain/repositories/room_repository.dart';
import 'package:flutter/foundation.dart';
import '../../../permissions/presentation/cubit/permissions_cubit.dart';
import '../../../auth/presentation/login/login_cubit.dart';
import '../../../categories/presentation/categories/widgets/activity_type_dialog.dart';
import '../../../categories/domain/entities/activity_type_entity.dart';

class RoomDialog extends StatefulWidget {
  final String loungeId;
  final bool Function()? canSubmit;
  final RoomEntity? room;
  final CategoryCubit categoryCubit;
  final Future<bool> Function(RoomEntity)? onSave;

  const RoomDialog({
    super.key,
    required this.loungeId,
    this.canSubmit,
    required this.categoryCubit,
    this.room,
    this.onSave,
  });

  @override
  State<RoomDialog> createState() => _RoomDialogState();
}

class _RoomDialogState extends State<RoomDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameArController;
  late TextEditingController _nameEnController;
  late TextEditingController _descriptionArController;
  late TextEditingController _descriptionEnController;
  late TextEditingController _hourlyRateSingleController;
  late TextEditingController _hourlyRateMultiController;
  late TextEditingController _maxCapacityController;
  late TextEditingController _controllersController;
  late TextEditingController _screenSizeController;
  late TextEditingController _extraPriceController;

  final List<String> _selectedActivityIds = [];
  final List<String> _featuresAr = [];
  final List<String> _featuresEn = [];

  RoomStatusEnum _selectedStatus = RoomStatusEnum.available;
  String? _selectedSpaceTypeId;
  List<SelectedImage> _roomImages = [];
  bool _isUploading = false;

  RoomSpaceType? _spaceTypeFor(List<RoomSpaceType> types) {
    if (_selectedSpaceTypeId != null) {
      return types.where((type) => type.id == _selectedSpaceTypeId).firstOrNull;
    }
    final existing = widget.room;
    if (existing != null) {
      return types
          .where(
            (type) => type.categoryKey == roomSpaceTypeKey(existing.spaceType),
          )
          .firstOrNull;
    }
    return types.firstOrNull;
  }

  Future<void> _editActivity([ActivityTypeEntity? activity]) =>
      showDialog<void>(
        context: context,
        builder: (_) => ActivityTypeDialog(
          activity: activity,
          loungeId: widget.loungeId,
          onSave: (value) async {
            if (widget.canSubmit?.call() == false) return null;
            return widget.categoryCubit.saveActivityType(value);
          },
        ),
      );

  @override
  void initState() {
    super.initState();
    final r = widget.room;
    _nameArController = TextEditingController(text: r?.nameAr);
    _nameEnController = TextEditingController(text: r?.nameEn);
    _descriptionArController = TextEditingController(text: r?.descriptionAr);
    _descriptionEnController = TextEditingController(text: r?.descriptionEn);
    _hourlyRateSingleController = TextEditingController(
      text: r?.hourlyRateSingle.toString() ?? '0.0',
    );
    _hourlyRateMultiController = TextEditingController(
      text: r?.hourlyRateMulti.toString() ?? '0.0',
    );
    _maxCapacityController = TextEditingController(
      text: r?.maxCapacity.toString() ?? (r?.isOpenArea == true ? '2' : '4'),
    );
    _controllersController = TextEditingController(
      text: r?.controllersCount.toString() ?? '2',
    );
    _screenSizeController = TextEditingController(text: r?.screenSize ?? '43"');
    _extraPriceController = TextEditingController(
      text: r?.extraControllerPrice.toString() ?? '0.0',
    );

    _selectedSpaceTypeId = r?.spaceTypeId;

    _selectedStatus = r?.status ?? RoomStatusEnum.available;
    if (r != null) {
      _selectedActivityIds.addAll(r.activityIds);
      _featuresAr.addAll(r.featuresAr);
      _featuresEn.addAll(r.featuresEn);
    }
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    _descriptionArController.dispose();
    _descriptionEnController.dispose();
    _hourlyRateSingleController.dispose();
    _hourlyRateMultiController.dispose();
    _maxCapacityController.dispose();
    _controllersController.dispose();
    _screenSizeController.dispose();
    _extraPriceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isUploading || widget.canSubmit?.call() == false) return;
    final form = _formKey.currentState;
    if (form != null && form.validate()) {
      final selectedSpaceType = _spaceTypeFor(
        context.read<RoomCubit>().state.spaceTypes,
      );
      if (selectedSpaceType == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppStrings.roomSpaceTypesUnavailable)),
        );
        return;
      }
      if (_roomImages.isEmpty && (widget.room?.images.isEmpty ?? true)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.minImagesError),
            backgroundColor: AppColors.danger,
          ),
        );
        return;
      }

      setState(() => _isUploading = true);

      try {
        List<String> images = widget.room?.images ?? [];
        if (_roomImages.isNotEmpty) {
          final newUrls = await sl<StorageService>().uploadRoomImages(
            _roomImages.map((e) => e.bytes).toList(),
            _roomImages.map((e) => e.name).toList(),
            widget.loungeId,
          );
          images = [...images, ...newUrls];
        }

        if (mounted && widget.canSubmit?.call() != false) {
          final isOpenArea = selectedSpaceType.categoryKey == 'open_area';
          final activityTypes = context
              .read<CategoryCubit>()
              .state
              .activityTypes;
          final selectedActivities = activityTypes
              .where((activity) => _selectedActivityIds.contains(activity.id))
              .toList();
          if (selectedActivities.length != _selectedActivityIds.length) {
            throw StateError('Selected room activities are unavailable.');
          }

          final requiresScreen = roomRequiresEquipment(
            widget.room?.requiresScreen,
            selectedActivities.any((activity) => activity.requiresScreen),
          );
          final requiresControllers = roomRequiresEquipment(
            widget.room?.requiresControllers,
            selectedActivities.any((activity) => activity.requiresControllers),
          );
          final supportsMultiRate = roomUsesMultiRate(
            widget.room?.pricingModel,
            selectedActivities.any(
              (activity) => activity.pricingModel == 'single_multi_hour',
            ),
          );
          final categories = selectedActivities
              .map((activity) => activity.category)
              .where((value) => value.trim().isNotEmpty)
              .toSet();
          final resourceType = roomResourceTypeForSave(
            widget.room?.resourceType,
            categories,
          );
          final pricingModel = roomPricingModelForSave(
            widget.room?.pricingModel,
            supportsMultiRate
                ? 'single_multi_hour'
                : selectedActivities.firstOrNull?.pricingModel ??
                      'per_room_hour',
          );

          final singleRate =
              double.tryParse(_hourlyRateSingleController.text) ?? 0.0;
          final multiRate = supportsMultiRate
              ? (double.tryParse(_hourlyRateMultiController.text) ?? singleRate)
              : singleRate;

          final room = RoomEntity(
            id: widget.room?.id ?? const Uuid().v4(),
            loungeId: widget.loungeId,
            nameAr: _nameArController.text,
            nameEn: _nameEnController.text,
            descriptionAr: _descriptionArController.text,
            descriptionEn: _descriptionEnController.text,
            spaceType: selectedSpaceType.name,
            spaceTypeId: selectedSpaceType.id,
            hourlyRateSingle: singleRate,
            hourlyRateMulti: multiRate,
            extraControllerPrice: requiresControllers
                ? (double.tryParse(_extraPriceController.text) ?? 0)
                : (widget.room?.extraControllerPrice ?? 0),
            maxCapacity:
                int.tryParse(_maxCapacityController.text) ??
                (isOpenArea ? 2 : 4),
            controllersCount: requiresControllers
                ? (int.tryParse(_controllersController.text) ?? 2)
                : (widget.room?.controllersCount ?? 0),
            screenSize: requiresScreen
                ? _screenSizeController.text
                : (widget.room?.screenSize ?? ''),
            resourceType: resourceType,
            requiresScreen: requiresScreen,
            requiresControllers: requiresControllers,
            pricingModel: pricingModel,
            activityIds: _selectedActivityIds,
            featuresAr: _featuresAr,
            featuresEn: _featuresEn,
            images: images,
            isAvailable: _selectedStatus == RoomStatusEnum.available,
            status: _selectedStatus,
            hasOffer: widget.room?.hasOffer ?? false,
            offerTitle: widget.room?.offerTitle,
            offerTag: widget.room?.offerTag,
            activePromotionId: widget.room?.activePromotionId,
            openTimeEnabled: widget.room?.openTimeEnabled ?? false,
            openTimePricingMode:
                widget.room?.openTimePricingMode ?? 'same_hourly',
            openTimeCustomHourlyRate: widget.room?.openTimeCustomHourlyRate,
            openTimePriceMultiplier:
                widget.room?.openTimePriceMultiplier ?? 1.0,
            openTimeMinimumMinutes: widget.room?.openTimeMinimumMinutes ?? 30,
            openTimeRoundingMinutes: widget.room?.openTimeRoundingMinutes ?? 15,
            openTimeMaxMinutes: widget.room?.openTimeMaxMinutes,
            openTimeBufferBeforeBookingMinutes:
                widget.room?.openTimeBufferBeforeBookingMinutes ?? 15,
          );

          final saved = await widget.onSave?.call(room) ?? false;
          if (mounted && saved) Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${AppStrings.error}: $e'),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<PermissionsCubit?>();
    if (widget.canSubmit?.call() == false) {
      return AlertDialog(content: Text(AppStrings.unauthorizedAccessMsg));
    }
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final roomState = context.watch<RoomCubit>().state;
    final spaceTypes = roomState.spaceTypes;
    final effectiveSpaceType = _spaceTypeFor(spaceTypes);
    final effectiveSpaceTypeId = effectiveSpaceType?.id;
    final isOpenArea = effectiveSpaceType?.categoryKey == 'open_area';
    final categoryState = context.watch<CategoryCubit>().state;
    final activityTypes = categoryState.activityTypes;
    final scopedActivities = activityTypes
        .where(
          (activity) =>
              activity.loungeId == null || activity.loungeId == widget.loungeId,
        )
        .toList();
    final actor = context.read<LoginCubit>().state.user;
    final canManageActivities =
        actor?.isOwner == true || actor?.isSuperAdmin == true;
    final selectedActivities = activityTypes
        .where((activity) => _selectedActivityIds.contains(activity.id))
        .toList();
    final requiresScreen = roomRequiresEquipment(
      widget.room?.requiresScreen,
      selectedActivities.any((activity) => activity.requiresScreen),
    );
    final requiresControllers = roomRequiresEquipment(
      widget.room?.requiresControllers,
      selectedActivities.any((activity) => activity.requiresControllers),
    );
    final supportsMultiRate = roomUsesMultiRate(
      widget.room?.pricingModel,
      selectedActivities.any(
        (activity) => activity.pricingModel == 'single_multi_hour',
      ),
    );

    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12.w : 24.w,
        vertical: 24.h,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 800,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16.r : 32.r),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                SizedBox(height: 32.h),
                if (spaceTypes.isNotEmpty)
                  CustomDropdown<String>(
                    label: AppStrings.spaceType,
                    value: effectiveSpaceTypeId,
                    items: spaceTypes.map((type) => type.id).toList(),
                    itemLabel: (id) =>
                        spaceTypes
                            .where((type) => type.id == id)
                            .map((type) => type.label)
                            .firstOrNull ??
                        id,
                    onChanged: (v) => setState(() => _selectedSpaceTypeId = v),
                  )
                else if (roomState.spaceTypesStatus == RoomStatus.loading)
                  const LinearProgressIndicator()
                else
                  TextButton.icon(
                    onPressed: context.read<RoomCubit>().loadSpaceTypes,
                    icon: const Icon(Icons.refresh),
                    label: Text(AppStrings.roomSpaceTypesUnavailable),
                  ),
                SizedBox(height: 24.h),
                Text(
                  AppStrings.roomActivities,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 10.h),
                Text(AppStrings.roomActivitiesOptional),
                if (canManageActivities)
                  TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: Text(AppStrings.addNewActivity),
                    onPressed: _isUploading ? null : _editActivity,
                  ),
                if (activityTypes.isEmpty && categoryState.status.isLoading)
                  const LinearProgressIndicator()
                else if (activityTypes.isEmpty)
                  Text(AppStrings.roomActivitiesOptional)
                else
                  RoomActivitySelector(
                    activities: scopedActivities,
                    onEdit: canManageActivities && !_isUploading
                        ? _editActivity
                        : null,
                    selectedIds: _selectedActivityIds,
                    onChanged: (id, selected) {
                      setState(() {
                        if (selected) {
                          if (!_selectedActivityIds.contains(id)) {
                            _selectedActivityIds.add(id);
                          }
                        } else {
                          _selectedActivityIds.remove(id);
                        }
                      });
                    },
                  ),
                if (widget.room != null) ...[
                  TextButton.icon(
                    icon: const Icon(Icons.tune),
                    label: Text(AppStrings.activityPricing),
                    onPressed:
                        _isUploading ||
                            !setEquals(
                              widget.room!.activityIds.toSet(),
                              _selectedActivityIds.toSet(),
                            )
                        ? null
                        : () => showDialog<bool>(
                            context: context,
                            builder: (_) => BlocProvider(
                              create: (_) => RoomActivityPricingCubit(
                                sl<RoomRepository>(),
                                widget.room!.id,
                                canAccess: widget.canSubmit,
                              ),
                              child: const RoomActivityPricingDialog(),
                            ),
                          ),
                  ),
                  Text(
                    AppStrings.activityPricingSaveAssignmentsFirst,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
                SizedBox(height: 24.h),
                AppMultiImagePicker(
                  label: AppStrings.roomStationImage,
                  initialUrls: widget.room?.images,
                  onImagesSelected: (images) {
                    _roomImages = images;
                  },
                ),
                SizedBox(height: 24.h),
                RoomBasicInfoForm(
                  nameArController: _nameArController,
                  nameEnController: _nameEnController,
                  descriptionArController: _descriptionArController,
                  descriptionEnController: _descriptionEnController,
                  hourlyRateSingleController: _hourlyRateSingleController,
                  hourlyRateMultiController: _hourlyRateMultiController,
                  isOpenArea: isOpenArea,
                  supportsMultiRate: supportsMultiRate,
                ),
                SizedBox(height: 20.h),
                RoomSpecsForm(
                  capacityController: _maxCapacityController,
                  controllersController: _controllersController,
                  screenSizeController: _screenSizeController,
                  extraPriceController: _extraPriceController,
                  selectedSpaceTypeId: effectiveSpaceType?.categoryKey,
                  requiresControllers: requiresControllers,
                  requiresScreen: requiresScreen,
                  status: _selectedStatus,
                  onStatusChanged: (v) {
                    if (v != null) {
                      setState(() => _selectedStatus = v);
                    }
                  },
                  featuresEn: _featuresEn,
                  onFeatureChanged: (feature, selected) {
                    setState(() {
                      if (selected) {
                        if (!_featuresEn.contains(feature)) {
                          _featuresEn.add(feature);
                          _featuresAr.add(feature);
                        }
                      } else {
                        final idx = _featuresEn.indexOf(feature);
                        if (idx != -1) {
                          _featuresEn.removeAt(idx);
                          _featuresAr.removeAt(idx);
                        }
                      }
                    });
                  },
                ),
                SizedBox(height: 24.h),
                RoomFeaturesSection(
                  featuresAr: _featuresAr,
                  featuresEn: _featuresEn,
                  selectedActivityIds: _selectedActivityIds,
                  activitiesList: activityTypes,
                  onAddFeature: (en, ar) => setState(() {
                    _featuresEn.add(en);
                    _featuresAr.add(ar);
                  }),
                  onRemoveFeature: (idx) => setState(() {
                    _featuresEn.removeAt(idx);
                    _featuresAr.removeAt(idx);
                  }),
                  onToggleTag: (tag) => setState(() {
                    if (_featuresEn.contains(tag)) {
                      final idx = _featuresEn.indexOf(tag);
                      _featuresEn.removeAt(idx);
                      _featuresAr.removeAt(idx);
                    } else {
                      _featuresEn.add(tag);
                      _featuresAr.add(tag);
                    }
                  }),
                ),
                if (widget.room != null) ...[
                  SizedBox(height: 24.h),
                  AuditTimeline(
                    entityType: 'room',
                    entityId: widget.room!.id,
                    loungeId: widget.loungeId,
                  ),
                ],
                SizedBox(height: 32.h),
                _buildActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          widget.room == null ? AppStrings.addNewRoom : AppStrings.editRoom,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Orbitron',
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16.w,
      runSpacing: 12.h,
      children: [
        AppButton(
          text: AppStrings.cancel,
          variant: AppButtonVariant.outlined,
          onPressed: () => Navigator.pop(context),
        ),
        AppButton(
          text: widget.room == null
              ? AppStrings.createStation
              : AppStrings.updateStation,
          isLoading: _isUploading,
          onPressed: _submit,
        ),
      ],
    );
  }
}
