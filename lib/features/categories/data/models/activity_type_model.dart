import 'package:play_spot_dashboard/features/categories/domain/entities/activity_type_entity.dart';

class ActivityTypeModel extends ActivityTypeEntity {
  const ActivityTypeModel({
    required super.id,
    super.loungeId,
    required super.name,
    required super.label,
    super.sortOrder = 0,
    super.category = 'other',
    super.iconName = 'category',
    super.imageUrl,
    super.pricingModel = 'per_room_hour',
    super.requiresScreen = false,
    super.requiresControllers = false,
  });

  factory ActivityTypeModel.fromJson(Map<String, dynamic> json) {
    final rawImg = json['image_url']?.toString().trim();
    return ActivityTypeModel(
      id: json['id']?.toString() ?? '',
      loungeId: json['lounge_id'] as String?,
      name: json['name']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      sortOrder: json['sort_order'] ?? 0,
      category: json['category']?.toString() ?? 'other',
      iconName: json['icon_name']?.toString() ?? 'category',
      imageUrl: rawImg != null && rawImg.isNotEmpty ? rawImg : null,
      pricingModel: json['pricing_model']?.toString() ?? 'per_room_hour',
      requiresScreen: json['requires_screen'] as bool? ?? false,
      requiresControllers: json['requires_controllers'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    final trimmedImg = imageUrl?.trim();
    return {
      if (id.isNotEmpty) 'id': id,
      if (loungeId != null) 'lounge_id': loungeId,
      'name': name,
      'label': label,
      'sort_order': sortOrder,
      'category': category,
      'icon_name': iconName,
      'image_url': trimmedImg != null && trimmedImg.isNotEmpty
          ? trimmedImg
          : null,
      'pricing_model': pricingModel,
      'requires_screen': requiresScreen,
      'requires_controllers': requiresControllers,
    };
  }

  Map<String, dynamic> toCacheJson() {
    return {
      ...toJson(),
      'category': category,
      'icon_name': iconName,
      'image_url': imageUrl,
      'pricing_model': pricingModel,
      'requires_screen': requiresScreen,
      'requires_controllers': requiresControllers,
    };
  }
}
