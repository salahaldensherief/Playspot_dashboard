import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_spot_dashboard/features/categories/domain/entities/activity_type_entity.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/widgets/room_activity_selector.dart';

void main() {
  for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
    testWidgets('activity search retains hidden assignments in $direction', (
      tester,
    ) async {
      final selected = <String>['cards'];
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: direction,
            child: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => RoomActivitySelector(
                  activities: const [
                    ActivityTypeEntity(
                      id: 'game',
                      name: 'Football 26',
                      label: 'لعبة كورة',
                      category: 'game',
                    ),
                    ActivityTypeEntity(
                      id: 'cards',
                      name: 'cards',
                      label: 'كوتشينة',
                      category: 'tabletop',
                    ),
                  ],
                  selectedIds: selected,
                  onChanged: (id, value) => setState(() {
                    value ? selected.add(id) : selected.remove(id);
                  }),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'Football');
      await tester.pump();
      expect(find.text('لعبة كورة'), findsOneWidget);
      expect(find.text('كوتشينة'), findsNothing);
      await tester.tap(find.byType(FilterChip));
      await tester.pump();
      expect(selected, containsAll(['cards', 'game']));
      await tester.enterText(find.byType(TextField), 'كوتشينة');
      await tester.pump();
      expect(
        tester.widget<FilterChip>(find.byType(FilterChip)).selected,
        isTrue,
      );
      await tester.enterText(find.byType(TextField), 'no-such-game');
      await tester.pump();
      expect(find.byType(FilterChip), findsNothing);
      expect(selected, containsAll(['cards', 'game']));
      expect(tester.takeException(), isNull);
    });
  }
}
