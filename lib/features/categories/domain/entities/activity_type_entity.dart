import 'package:equatable/equatable.dart';

class ActivityTypeEntity extends Equatable {
  final String id;
  final String? loungeId;
  final String name;
  final String label;
  final int sortOrder;
  final String category;
  final String iconName;
  final String? imageUrl;
  final String pricingModel;
  final bool requiresScreen;
  final bool requiresControllers;

  const ActivityTypeEntity({
    required this.id,
    this.loungeId,
    required this.name,
    required this.label,
    this.sortOrder = 0,
    this.category = 'other',
    this.iconName = 'category',
    this.imageUrl,
    this.pricingModel = 'per_room_hour',
    this.requiresScreen = false,
    this.requiresControllers = false,
  });

  @override
  List<Object?> get props => [
    id,
    loungeId,
    name,
    label,
    sortOrder,
    category,
    iconName,
    imageUrl,
    pricingModel,
    requiresScreen,
    requiresControllers,
  ];
}
