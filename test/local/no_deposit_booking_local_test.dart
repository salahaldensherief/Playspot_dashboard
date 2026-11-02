// Actual Dashboard Auth/data sources; NOT interactive UI acceptance.
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:play_spot_dashboard/features/bookings/data/datasources/booking_remote_data_source_impl.dart';
import 'package:play_spot_dashboard/features/rooms/data/datasources/room_remote_data_source.dart';
import 'package:play_spot_dashboard/features/rooms/data/models/room_model.dart';

class _LocalTransport extends http.BaseClient {
  final inner = http.Client();
  bool loseAck = false;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request.url.origin != 'http://127.0.0.1:56821') {
      throw StateError('Nonlocal request blocked');
    }
    request.followRedirects = false;
    final response = await inner.send(request);
    if (loseAck &&
        request.url.path.endsWith('verify_booking_no_deposit_transfer') &&
        response.statusCode == 200) {
      loseAck = false;
      await response.stream.drain<void>();
      throw http.ClientException('Synthetic lost ACK');
    }
    return response;
  }

  @override
  void close() {
    inner.close();
    super.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final directory = Platform.environment['PLAYSPOT_LOCAL_TEST_DIR'];
  test(
    'Dashboard configuration or no-deposit settlement against real local Auth',
    () async {
      HttpOverrides.global = null;
      SharedPreferences.setMockInitialValues({});
      Future<dynamic> load(String n) async =>
          jsonDecode(await File('$directory/$n').readAsString());
      final input = await load('no-deposit-client-input.json') as Map,
          accounts = await load('accounts.json') as List;
      final config =
          jsonDecode(await File('.env.dev-local.json').readAsString()) as Map;
      expect(config['SUPABASE_URL'], 'http://127.0.0.1:56821');
      final phase =
              Platform.environment['PLAYSPOT_ACTIVITY_STAGE'] ?? 'configure',
          role = phase == 'configure' ? 'owner' : 'cashier';
      final account = accounts.singleWhere((a) => a['persona'] == role) as Map,
          transport = _LocalTransport();
      final client = SupabaseClient(
        config['SUPABASE_URL'],
        config['SUPABASE_ANON_KEY'],
        httpClient: transport,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      addTearDown(() async {
        await client.dispose();
        transport.close();
      });
      expect((account['email'] as String).endsWith('@example.invalid'), isTrue);
      await client.auth.signInWithPassword(
        email: account['email'],
        password: account['password'],
      );
      expect(client.auth.currentUser?.id, input[role]);
      if (phase == 'configure') {
        final rooms = RoomRemoteDataSourceImpl(client);
        await rooms.addRoom(
          RoomModel(
            id: input['room'],
            loungeId: input['lounge'],
            nameAr: 'غرفة الأنشطة بدون عربون',
            nameEn: 'No deposit activities',
            spaceTypeId: '',
            isAvailable: true,
            images: const [],
            capacity: 4,
            featuresAr: const [],
            featuresEn: const [],
            hourlyRateSingle: 100,
            hourlyRateMulti: 100,
            controllersCount: 2,
            screenSize: '55',
            resourceType: 'console',
            requiresScreen: true,
            requiresControllers: true,
            pricingModel: 'single_multi_hour',
            activityIds: [input['cards']],
          ),
        );
        final pricing = await rooms.getActivityPricing(input['room']);
        final saved = await rooms.configureActivityPricing(
          input['room'],
          'mixed',
          pricing.activities
              .map(
                (a) => a.copyWith(
                  enabled: true,
                  inherit: false,
                  overrideMinor: 6000,
                ),
              )
              .toList(),
        );
        expect(saved.activities.single.singleRate, 60);
        final equipment = await client
            .from('rooms')
            .select('device_type,controllers_count,screen_size')
            .eq('id', input['room'])
            .single();
        // This synthetic room has no recorded gaming device; keep that valid.
        expect(equipment['device_type'], isNull);
        expect(equipment['controllers_count'], 2);
        expect(equipment['screen_size'], '55');
      } else {
        expect(phase, 'settle');
        final state = await load('no-deposit-client-state.json') as Map,
            booking = state['booking'] as String;
        final source = BookingRemoteDataSourceImpl(client);
        final page = await source.getLoungeBookingsPage(
          loungeId: input['lounge'],
        );
        final before = page.items.singleWhere((b) => b.id == booking);
        expect(before.canStartSession, isTrue);
        expect(before.paymentAfterPlay, isTrue);
        expect(before.agreedActivityHourlyRate, 60);
        await source.startBookingSession(booking);
        await source.startBookingSession(booking);
        final live = await client.rpc(
          'get_live_bookings_with_items',
          params: {'p_lounge_id': input['lounge']},
        );
        final active = (live as List).singleWhere((b) => b['id'] == booking);
        expect(active['selected_activity_id'], input['cards']);
        expect(active['deposit_required'], isFalse);
        await client.rpc(
          'complete_booking_session',
          params: {'p_booking_id': booking},
        );
        final completed = (await source.getLoungeBookingsPage(
          loungeId: input['lounge'],
        )).items.singleWhere((b) => b.id == booking);
        expect(completed.canVerifyNoDepositTransfer, isTrue);
        Future<void> verify() =>
            BookingRemoteDataSourceImpl(client).verifyNoDepositTransfer(
              bookingId: booking,
              shiftId: input['shift'],
              evidenceReference: 'SYNTHETIC LOCAL TRANSFER ATTESTATION ONLY',
              expectedAmountMinor: 6000,
            );
        transport.loseAck = true;
        await expectLater(verify(), throwsA(isA<http.ClientException>()));
        expect(transport.loseAck, isFalse);
        await verify();
        final row = await client
            .from('bookings')
            .select('status,payment_status,total_price')
            .eq('id', booking)
            .single();
        expect(row['status'], 'completed');
        expect(row['payment_status'], 'paid');
        expect(row['total_price'], 60);
      }
      final report = Platform.environment['PLAYSPOT_LOCAL_TEST_REPORT'];
      if (report != null) {
        await File(report).writeAsString(
          jsonEncode({
            'environment': config['SUPABASE_URL'],
            'phase': phase,
            'room': input['room'],
            'rate': 60,
            'evidence':
                'Actual Dashboard Auth/owner room configuration or cashier API/operational projections/lost ACK retry; not UI/bank acceptance',
          }),
        );
      }
    },
    skip: directory == null ? 'Explicit isolated environment required' : false,
  );
}
