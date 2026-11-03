import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:play_spot_dashboard/features/categories/data/data_source/remote/category_remote_data_source.dart';
import 'package:play_spot_dashboard/features/categories/data/models/activity_type_model.dart';
import 'package:play_spot_dashboard/features/bookings/data/datasources/booking_remote_data_source_impl.dart';

void main() {
  test('owner activity scope survives DTO/cache and uses scoped RPC', () async {
    const activity = ActivityTypeModel(
      id: '',
      loungeId: 'A',
      name: 'cards',
      label: 'Cards',
    );
    expect(ActivityTypeModel.fromJson(activity.toCacheJson()).loungeId, 'A');
    final requests = <http.Request>[];
    final client = SupabaseClient(
      'https://example.invalid',
      'synthetic-public',
      httpClient: MockClient((r) async {
        requests.add(r);
        return http.Response(
          jsonEncode({...activity.toJson(), 'id': 'new-activity'}),
          200,
          headers: {'content-type': 'application/json'},
          request: r,
        );
      }),
    );
    addTearDown(client.dispose);
    final saved = await CategoryRemoteSourceImpl(
      client,
    ).addActivityType(activity);
    expect(saved.id, 'new-activity');
    expect(requests.single.url.path, '/rest/v1/rpc/save_owner_room_activity');
    expect(jsonDecode(requests.single.body)['p_lounge_id'], 'A');
  });
  test(
    'hold uses actual signed-in actor, not null or an impersonated customer',
    () async {
      final requests = <http.Request>[];
      final client = SupabaseClient(
        'https://example.invalid',
        'synthetic-public',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((r) async {
          requests.add(r);
          return http.Response(
            '{"success":true}',
            200,
            headers: {'content-type': 'application/json'},
            request: r,
          );
        }),
      );
      addTearDown(client.dispose);
      final source = BookingRemoteDataSourceImpl(client);
      final start = DateTime.utc(2030), end = DateTime.utc(2030, 1, 1, 1);
      await expectLater(
        source.verifyAndHoldSlot(
          roomId: 'room',
          startTime: start,
          endTime: end,
        ),
        throwsA(isA<AuthException>()),
      );
      expect(requests, isEmpty);
      await client.auth.recoverSession(
        jsonEncode({
          'access_token': 'synthetic-token',
          'refresh_token': 'synthetic-refresh',
          'token_type': 'bearer',
          'user': {
            'id': 'cashier-a',
            'aud': 'authenticated',
            'app_metadata': {},
            'user_metadata': {},
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      await source.verifyAndHoldSlot(
        roomId: 'room',
        startTime: start,
        endTime: end,
      );
      expect(jsonDecode(requests.single.body)['p_user_id'], 'cashier-a');
      await expectLater(
        source.verifyAndHoldSlot(
          roomId: 'room',
          startTime: start,
          endTime: end,
          userId: 'customer-b',
        ),
        throwsA(isA<AuthException>()),
      );
      expect(requests, hasLength(1));
    },
  );
}
