// Actual local Supabase + Dashboard repository. Never included in application builds.
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:play_spot_dashboard/features/bookings/data/datasources/booking_remote_data_source_impl.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:play_spot_dashboard/features/rooms/data/datasources/room_remote_data_source.dart';
import 'package:play_spot_dashboard/features/rooms/data/models/room_model.dart';
import 'package:play_spot_dashboard/features/rooms/data/repositories/room_repository_impl.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_activity_pricing.dart';
import '../support/mock_local_cache_service.dart';

class _LocalTransport extends http.BaseClient {
  final inner = http.Client();
  bool loseCashAck = false;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request.url.origin != 'http://127.0.0.1:56821') {
      throw StateError('Nonlocal request blocked');
    }
    request.followRedirects = false;
    final response = await inner.send(request);
    if (loseCashAck &&
        request.url.path.endsWith('checkout_booking_cash_atomic') &&
        response.statusCode == 200) {
      loseCashAck = false;
      await response.stream.drain<void>();
      throw http.ClientException('Synthetic lost acknowledgement');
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
    'actual Dashboard owner activity configuration',
    () async {
      HttpOverrides.global = null;
      Future<dynamic> load(String n) async =>
          jsonDecode(await File('$directory/$n').readAsString());
      final input = await load('activity-client-input.json') as Map;
      final accounts = await load('accounts.json') as List;
      final config =
          jsonDecode(await File('.env.dev-local.json').readAsString()) as Map;
      expect(config['SUPABASE_URL'], 'http://127.0.0.1:56821');
      final transport = _LocalTransport();
      final owner = SupabaseClient(
        config['SUPABASE_URL'],
        config['SUPABASE_ANON_KEY'],
        httpClient: transport,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      addTearDown(() async {
        await owner.dispose();
        transport.close();
      });
      final account =
          accounts.singleWhere((a) => a['persona'] == 'owner') as Map;
      expect((account['email'] as String).endsWith('@example.invalid'), isTrue);
      try {
        await owner.auth.signInWithPassword(
          email: account['email'],
          password: account['password'],
        );
      } catch (e) {
        fail(
          'Synthetic owner Auth failed (${e.runtimeType}); credentials suppressed',
        );
      }
      expect(owner.auth.currentUser?.id, input['owner']);
      final source = RoomRemoteDataSourceImpl(owner),
          repo = RoomRepositoryImpl(
            RoomRemoteDataSourceImpl(owner),
            MockLocalCacheService(),
          );
      final phase =
          Platform.environment['PLAYSPOT_ACTIVITY_STAGE'] ?? 'configure';
      final roomId = input['room'] as String;
      final existing = await owner
          .from('rooms')
          .select('id,device_type,controllers_count,screen_size,resource_type')
          .eq('id', roomId)
          .maybeSingle();
      if (existing == null) {
        expect(phase, 'configure');
        await source.addRoom(
          RoomModel(
            id: roomId,
            loungeId: input['lounge'],
            nameAr: 'غرفة الأنشطة التجريبية',
            nameEn: 'Synthetic activity room',
            spaceTypeId: '',
            isAvailable: true,
            images: const [],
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
            activityIds: [input['cards'], input['game']],
          ),
        );
      }
      final before = await owner
          .from('rooms')
          .select(
            'device_type,controllers_count,screen_size,resource_type,requires_screen,requires_controllers',
          )
          .eq('id', roomId)
          .single();
      var read = await repo.getActivityPricing(roomId);
      expect(read.isRight(), isTrue);
      var current = read.getOrElse(
        () => throw StateError('Canonical read failed'),
      );
      expect(current.canConfigure, isTrue);
      Future<RoomActivityPricing> save(
        String mode,
        int cards, {
        bool inheritGame = false,
      }) async {
        final entries = current.activities
            .map(
              (a) => a.copyWith(
                enabled: true,
                inherit: inheritGame && a.id == input['game'],
                overrideMinor: a.id == input['cards'] ? cards : 10000,
              ),
            )
            .toList();
        final result = await repo.configureActivityPricing(
          roomId,
          mode,
          entries,
        );
        expect(result.isRight(), isTrue);
        current = result.getOrElse(
          () => throw StateError('Canonical save not confirmed'),
        );
        return current;
      }

      if (phase == 'configure') {
        await save('unified', 6000);
        expect(
          current.activities
              .firstWhere((a) => a.id == input['cards'])
              .singleRate,
          100,
        );
        await save('activity_specific', 6000);
        expect(
          current.activities
              .firstWhere((a) => a.id == input['cards'])
              .singleRate,
          60,
        );
        await save('mixed', 6000, inheritGame: true);
        expect(
          current.activities
              .firstWhere((a) => a.id == input['game'])
              .priceSource,
          'room_base',
        );
        expect(
          current.activities
              .firstWhere((a) => a.id == input['game'])
              .singleRate,
          100,
        );
      } else {
        expect(phase, 'change-rate');
        await save('mixed', 8000, inheritGame: true);
        expect(
          current.activities
              .firstWhere((a) => a.id == input['cards'])
              .singleRate,
          80,
        );
      }
      final after = await owner
          .from('rooms')
          .select(
            'device_type,controllers_count,screen_size,resource_type,requires_screen,requires_controllers',
          )
          .eq('id', roomId)
          .single();
      expect(after, before);
      final report = Platform.environment['PLAYSPOT_LOCAL_TEST_REPORT'];
      if (report != null) {
        await File(report).writeAsString(
          jsonEncode({
            'environment': config['SUPABASE_URL'],
            'phase': phase,
            'room': roomId,
            'modes': phase == 'configure'
                ? ['unified', 'activity_specific', 'mixed']
                : ['mixed'],
            'cardsRate': phase == 'configure' ? 60 : 80,
            'equipmentPreserved': true,
            'evidence':
                'Actual Dashboard owner Auth, data source and repository RPC; not interactive UI E2E',
          }),
        );
      }
    },
    skip: Platform.environment['PLAYSPOT_ACTIVITY_STAGE'] == 'settle'
        ? 'Settlement phase'
        : directory == null
        ? 'Explicit isolated local directory required'
        : false,
  );
  test(
    'actual Dashboard deposit, session and cash with lost ACK',
    () async {
      HttpOverrides.global = null;
      SharedPreferences.setMockInitialValues({});
      Future<dynamic> load(String n) async =>
          jsonDecode(await File('$directory/$n').readAsString());
      final input = await load('activity-client-input.json') as Map;
      final state = await load('activity-client-state.json') as Map;
      final account = await load('activity-client-account.json') as Map;
      final config =
          jsonDecode(await File('.env.dev-local.json').readAsString()) as Map;
      expect(config['SUPABASE_URL'], 'http://127.0.0.1:56821');
      final transport = _LocalTransport();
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
      try {
        await client.auth.signInWithPassword(
          email: account['email'],
          password: account['password'],
        );
      } catch (e) {
        fail(
          'Local cashier Auth failed (${e.runtimeType}); credentials suppressed',
        );
      }
      expect(client.auth.currentUser?.id, input['cashier']);
      final source = BookingRemoteDataSourceImpl(client);
      final booking = state['booking'] as String;
      var row = await client
          .from('bookings')
          .select()
          .eq('id', booking)
          .single();
      expect(row['total_price'], 60);
      expect(row['deposit_amount'], 12);
      if (row['payment_status'] != 'paid') {
        if (row['deposit_paid'] != true) {
          await expectLater(
            source.startBookingSession(booking),
            throwsA(isA<PostgrestException>()),
          );
          await source.verifyManualDeposit(
            bookingId: booking,
            shiftId: input['shift'],
            evidenceReference: 'SYNTHETIC LOCAL ATTESTATION ONLY',
            fundsHolder: 'lounge',
          );
        }
        row = await client.from('bookings').select().eq('id', booking).single();
        expect(row['deposit_paid'], isTrue);
        expect(row['payment_status'], 'partial');
        if (row['status'] != 'completed') {
          if (row['status'] != 'in_progress') {
            await source.startBookingSession(booking);
          }
          await client.rpc(
            'complete_booking_session',
            params: {'p_booking_id': booking, 'p_action_by': input['cashier']},
          );
        }
        transport.loseCashAck = true;
        await expectLater(
          source.confirmCashPayment(booking, shiftId: input['shift']),
          throwsA(isA<http.ClientException>()),
        );
        expect(transport.loseCashAck, isFalse);
        await source.confirmCashPayment(booking, shiftId: input['shift']);
      }
      row = await client.from('bookings').select().eq('id', booking).single();
      expect(row['status'], 'completed');
      expect(row['payment_status'], 'paid');
      expect(row['total_price'], 60);
      expect(row['selected_activity_id'], input['cards']);
      expect(row['pricing_snapshot']['base_rate'], 60);
      final report = Platform.environment['PLAYSPOT_LOCAL_TEST_REPORT'];
      if (report != null) {
        await File(report).writeAsString(
          jsonEncode({
            'environment': config['SUPABASE_URL'],
            'booking': booking,
            'shift': input['shift'],
            'total': 60,
            'deposit': 12,
            'remainingCash': 48,
            'evidence':
                'Actual Dashboard cashier Auth/data source, denied unverified start, verified synthetic deposit, session RPC, lost cash ACK/retry; not interactive UI or real transfer',
          }),
        );
      }
    },
    skip:
        directory == null ||
            Platform.environment['PLAYSPOT_ACTIVITY_STAGE'] != 'settle'
        ? 'Explicit local settlement phase required'
        : false,
  );
}
