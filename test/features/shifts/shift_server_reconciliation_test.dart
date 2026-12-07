import 'package:flutter_test/flutter_test.dart';
import 'package:play_spot_dashboard/features/shifts/data/models/shift_model.dart';

void main() {
  group('S-17: Server-authoritative shift reconciliation & piastre precision', () {
    test(
      'uses server-provided expected_cash and difference without client recomputation',
      () {
        // Even if client-side starting + cash - expenses would equal 150,
        // the server's authoritative expected_cash (142.50) and difference (-7.50)
        // must be returned unchanged.
        final shift = ShiftModel.fromJson({
          'id': 'shift-s17',
          'lounge_id': 'lounge-1',
          'cashier_id': 'cashier-1',
          'status': 'closed',
          'financials_visible': true,
          'starting_cash': 100.0,
          'total_cash_sales': 60.0,
          'total_digital_sales': 40.0,
          'total_expenses': 10.0,
          'expected_cash': 142.50,
          'actual_cash_counted': 135.00,
          'difference': -7.50,
          'start_time': '2026-12-07T08:00:00Z',
        });

        expect(shift.calculatedExpectedCash, 142.50);
        expect(shift.calculatedDiscrepancy, -7.50);
      },
    );

    test(
      'integer-piastre arithmetic avoids IEEE-754 double drift on decimal amounts',
      () {
        final shift = ShiftModel.fromJson({
          'id': 'shift-s17-piastres',
          'lounge_id': 'lounge-1',
          'cashier_id': 'cashier-1',
          'status': 'closed',
          'financials_visible': true,
          'starting_cash': 0.10,
          'total_cash_sales': 0.20,
          'total_digital_sales': 0.10,
          'expected_cash': 0.30,
          'actual_cash_counted': 0.40,
          'start_time': '2026-12-07T08:00:00Z',
        });

        expect(shift.totalRevenue, 0.30);
        expect(shift.calculatedExpectedCash, 0.30);
        expect(shift.calculatedDiscrepancy, 0.10);
      },
    );
  });
}
