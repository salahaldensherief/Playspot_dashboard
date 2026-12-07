import 'package:flutter_test/flutter_test.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/widgets/room_resource_type.dart';

void main() {
  test('non-gaming activities do not clear existing console equipment', () {
    expect(roomRequiresEquipment(true, false), isTrue);
    expect(roomRequiresEquipment(false, false), isFalse);
    expect(roomRequiresEquipment(null, true), isTrue);
  });
  test('editing activities preserves the existing room device type', () {
    expect(
      roomResourceTypeForSave('console', {'console', 'tabletop'}),
      'console',
    );
    expect(roomResourceTypeForSave('pc', {'movie', 'game'}), 'pc');
    expect(roomResourceTypeForSave(null, {'console'}), 'console');
    expect(roomResourceTypeForSave(null, {'console', 'tabletop'}), 'mixed');
    expect(roomResourceTypeForSave(null, {}), 'other');
  });
  test(
    'activity changes do not hide or replace an existing multi-rate model',
    () {
      expect(roomUsesMultiRate('single_multi_hour', false), isTrue);
      expect(
        roomPricingModelForSave('single_multi_hour', 'per_room_hour'),
        'single_multi_hour',
      );
      expect(roomUsesMultiRate(null, false), isFalse);
      expect(roomPricingModelForSave(null, 'per_room_hour'), 'per_room_hour');
    },
  );
}
