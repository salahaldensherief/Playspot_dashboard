import 'package:flutter_test/flutter_test.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/widgets/room_resource_type.dart';

void main() {
  test('editing activities preserves the existing room device type', () {
    expect(
      roomResourceTypeForSave('console', {'console', 'tabletop'}),
      'console',
    );
    expect(roomResourceTypeForSave('pc', {'movie', 'game'}), 'pc');
    expect(roomResourceTypeForSave(null, {'console'}), 'console');
    expect(roomResourceTypeForSave(null, {'console', 'tabletop'}), 'mixed');
  });
}
