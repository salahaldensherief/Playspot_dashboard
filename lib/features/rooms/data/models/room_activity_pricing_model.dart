import '../../domain/entities/room_activity_pricing.dart';

RoomActivityPricing decodeRoomActivityPricing(dynamic raw, String roomId) {
  if (raw is! Map ||
      raw['room_id'] != roomId ||
      raw['activities'] is! List ||
      !['unified', 'activity_specific', 'mixed'].contains(raw['mode']) ||
      raw['can_configure'] is! bool) {
    throw const FormatException('Invalid room activity pricing response');
  }
  return RoomActivityPricing(
    roomId: roomId,
    mode: raw['mode'] as String,
    canConfigure: raw['can_configure'] as bool,
    revision: (raw['revision'] as num?)?.toInt(),
    activities: (raw['activities'] as List)
        .map((item) {
          if (item is! Map ||
              item['activity_id'] is! String ||
              item['enabled'] is! bool) {
            throw const FormatException('Invalid activity rate');
          }
          return RoomActivityRate(
            id: item['activity_id'] as String,
            label: (item['label'] ?? item['name'] ?? '').toString(),
            enabled: item['enabled'] as bool,
            overrideMinor: (item['hourly_rate_minor'] as num?)?.toInt(),
            singleRate: (item['base_hourly_rate_single'] as num?)?.toDouble(),
            multiRate: (item['base_hourly_rate_multi'] as num?)?.toDouble(),
            priceSource: item['price_source']?.toString() ?? 'room_base',
          );
        })
        .toList(growable: false),
  );
}
