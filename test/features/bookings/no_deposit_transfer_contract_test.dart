import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:play_spot_dashboard/features/bookings/data/datasources/booking_remote_data_source_impl.dart';
import 'package:play_spot_dashboard/features/bookings/data/models/booking_model.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Map<String, dynamic> row() => {
    'id': 'booking',
    'status': 'pending',
    'payment_status': 'unpaid',
    'payment_method': 'manual_transfer',
    'total_price': 60,
    'confirmation_status': 'confirmed',
    'deposit_required': false,
    'selected_activity_id': 'cards',
    'pricing_snapshot': {
      'base_rate': 60,
      'payment_after_play_allowed': true,
      'activity': {'label': 'Cards'},
    },
  };
  test(
    'agreed postpay activity can start; completion enables transfer attestation',
    () {
      final data = row();
      final pending = BookingModel.fromJson(data);
      expect(pending.canStartSession, isTrue);
      expect(pending.canVerifyNoDepositTransfer, isFalse);
      expect(pending.selectedActivityName, 'Cards');
      expect(pending.agreedActivityHourlyRate, 60);
      data['status'] = 'completed';
      expect(BookingModel.fromJson(data).canVerifyNoDepositTransfer, isTrue);
    },
  );
  test(
    'missing agreement does not turn legacy unpaid transfer into postpay',
    () {
      final data = row()..remove('pricing_snapshot');
      expect(BookingModel.fromJson(data).canStartSession, isFalse);
      data['status'] = 'completed';
      expect(BookingModel.fromJson(data).canVerifyNoDepositTransfer, isFalse);
    },
  );
  for (final status in ['partial', 'partially_paid']) {
    test(
      'verified $status deposit retains start eligibility without final collection',
      () {
        final data = row()
          ..addAll({
            'payment_status': status,
            'deposit_required': true,
            'deposit_paid': true,
            'deposit_amount': 12,
            'pricing_snapshot': {},
          });
        expect(BookingModel.fromJson(data).canStartSession, isTrue);
        data['deposit_paid'] = false;
        expect(BookingModel.fromJson(data).canStartSession, isFalse);
      },
    );
  }
  for (final validReceipt in [true, false]) {
    test(
      validReceipt
          ? 'lost transfer ACK survives data-source recreation'
          : 'unmatched transfer receipt cannot report success',
      () async {
        final requests = <http.Request>[];
        final client = SupabaseClient(
          'https://example.invalid',
          'test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            requests.add(request);
            if (validReceipt && requests.length == 1) {
              return http.Response('unavailable', 503, request: request);
            }
            final p = jsonDecode(request.body) as Map;
            return http.Response(
              jsonEncode({
                'booking_id': validReceipt
                    ? p['p_booking_id']
                    : 'another-booking',
                'shift_id': p['p_shift_id'],
                'operation_id': p['p_operation_id'],
                'movement_id': 'movement',
                'collected_minor': 6000,
                'replayed': true,
              }),
              200,
              headers: {'content-type': 'application/json'},
              request: request,
            );
          }),
        );
        addTearDown(client.dispose);
        await client.auth.recoverSession(
          jsonEncode({
            'access_token': 'synthetic-token',
            'refresh_token': 'synthetic-refresh',
            'token_type': 'bearer',
            'user': {
              'id': 'cashier',
              'aud': 'authenticated',
              'app_metadata': {},
              'user_metadata': {},
              'created_at': '2026-01-01T00:00:00Z',
            },
          }),
        );
        Future<void> verify() =>
            BookingRemoteDataSourceImpl(client).verifyNoDepositTransfer(
              bookingId: 'booking',
              shiftId: 'shift',
              evidenceReference: ' BANK-LOCAL ',
              expectedAmountMinor: 6000,
            );
        if (!validReceipt) {
          await expectLater(verify(), throwsA(isA<FormatException>()));
          return;
        }
        await expectLater(verify(), throwsA(anything));
        await verify();
        final first = jsonDecode(requests[0].body) as Map;
        final retry = jsonDecode(requests[1].body) as Map;
        expect(
          requests[0].url.path,
          '/rest/v1/rpc/verify_booking_no_deposit_transfer',
        );
        expect(first['p_evidence_reference'], 'BANK-LOCAL');
        expect(first['p_expected_amount_minor'], 6000);
        expect(retry['p_operation_id'], first['p_operation_id']);
      },
    );
  }
}
