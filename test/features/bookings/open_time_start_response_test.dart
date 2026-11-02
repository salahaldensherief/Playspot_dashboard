import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:play_spot_dashboard/features/bookings/data/datasources/booking_remote_data_source_impl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const roomId = '00000000-0000-0000-0000-000000000002';
  const bookingId = '00000000-0000-0000-0000-000000000003';
  late SupabaseClient client;
  late Object? responseBody;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    responseBody = {
      'success': true,
      'room_id': roomId,
      'booking_id': bookingId,
      'status': 'in_progress',
      'is_open_time': true,
      'started_at': '2026-10-24T12:00:00Z',
    };
    client = SupabaseClient(
      'https://start-fixture.invalid',
      'public-fixture-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        expect(request.url.path, endsWith('/rpc/start_open_time_session'));
        expect(jsonDecode(request.body)['p_room_id'], roomId);
        return http.Response(
          jsonEncode(responseBody),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }),
    );
  });

  test(
    'activity start retries same operation after lost ACK and retires only confirmed operation',
    () async {
      await client.dispose();
      final operations = <String>[];
      var loseAck = true;
      client = SupabaseClient(
        'https://start-fixture.invalid',
        'public-fixture-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          expect(
            request.url.path,
            endsWith('/rpc/start_room_activity_open_time_session'),
          );
          final payload = jsonDecode(request.body) as Map;
          expect(payload['p_activity_id'], 'cards');
          expect(payload['p_rate_revision'], 3);
          operations.add(payload['p_operation_id'] as String);
          if (loseAck) {
            loseAck = false;
            throw http.ClientException('Synthetic lost ACK');
          }
          return http.Response(
            jsonEncode({
              ...(responseBody as Map),
              'selected_activity_id': 'cards',
              'open_time_pricing_snapshot': {'effective_hourly_rate': 60},
            }),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
      );
      Future<Map<String, dynamic>> start() =>
          BookingRemoteDataSourceImpl(client).startOpenTimeSession(
            roomId: roomId,
            activityId: 'cards',
            rateRevision: 3,
          );
      await expectLater(start(), throwsA(isA<http.ClientException>()));
      await start();
      expect(operations[0], operations[1]);
      await start();
      expect(operations[2], isNot(operations[1]));
    },
  );

  test(
    'activity response must confirm the selected activity and agreed rate',
    () async {
      await client.dispose();
      client = SupabaseClient(
        'https://start-fixture.invalid',
        'public-fixture-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient(
          (r) async => http.Response(
            jsonEncode(responseBody),
            200,
            headers: {'content-type': 'application/json'},
            request: r,
          ),
        ),
      );
      await expectLater(
        BookingRemoteDataSourceImpl(
          client,
        ).startOpenTimeSession(roomId: roomId, activityId: 'cards'),
        throwsFormatException,
      );
    },
  );

  tearDown(() => client.dispose());

  test('accepts confirmed start for the requested room', () async {
    final result = await BookingRemoteDataSourceImpl(
      client,
    ).startOpenTimeSession(roomId: roomId);
    expect(result['booking_id'], bookingId);
  });

  for (final invalid in <Object?>[
    {'success': true},
    {
      'success': false,
      'room_id': roomId,
      'booking_id': bookingId,
      'status': 'in_progress',
      'is_open_time': true,
      'started_at': '2026-10-24T12:00:00Z',
    },
    {
      'success': true,
      'room_id': 'another-room',
      'booking_id': bookingId,
      'status': 'in_progress',
      'is_open_time': true,
      'started_at': '2026-10-24T12:00:00Z',
    },
    {
      'success': true,
      'room_id': roomId,
      'booking_id': bookingId,
      'status': 'completed',
      'is_open_time': true,
      'started_at': '2026-10-24T12:00:00Z',
    },
    {
      'success': true,
      'room_id': roomId,
      'booking_id': bookingId,
      'status': 'in_progress',
      'is_open_time': true,
      'started_at': 'invalid',
    },
    [],
  ]) {
    test('rejects unconfirmed start response $invalid', () async {
      responseBody = invalid;
      await expectLater(
        BookingRemoteDataSourceImpl(
          client,
        ).startOpenTimeSession(roomId: roomId),
        throwsFormatException,
      );
    });
  }
}
