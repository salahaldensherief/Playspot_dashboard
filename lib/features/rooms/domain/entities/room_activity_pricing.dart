import 'package:equatable/equatable.dart';

class RoomActivityRate extends Equatable {
  final String id;
  final String label;
  final bool enabled;
  final int? overrideMinor;
  final double? singleRate;
  final double? multiRate;
  final String priceSource;
  const RoomActivityRate({
    required this.id,
    required this.label,
    required this.enabled,
    this.overrideMinor,
    this.singleRate,
    this.multiRate,
    required this.priceSource,
  });
  RoomActivityRate copyWith({
    bool? enabled,
    int? overrideMinor,
    bool inherit = false,
  }) => RoomActivityRate(
    id: id,
    label: label,
    enabled: enabled ?? this.enabled,
    overrideMinor: inherit ? null : overrideMinor ?? this.overrideMinor,
    singleRate: singleRate,
    multiRate: multiRate,
    priceSource: priceSource,
  );
  @override
  List<Object?> get props => [
    id,
    label,
    enabled,
    overrideMinor,
    singleRate,
    multiRate,
    priceSource,
  ];
}

class RoomActivityPricing extends Equatable {
  final String roomId;
  final String mode;
  final bool canConfigure;
  final int? revision;
  final List<RoomActivityRate> activities;
  const RoomActivityPricing({
    required this.roomId,
    required this.mode,
    required this.canConfigure,
    this.revision,
    required this.activities,
  });
  @override
  List<Object?> get props => [roomId, mode, canConfigure, revision, activities];
}
