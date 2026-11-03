import 'dart:async';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:shared_preferences/shared_preferences.dart';
import '../../support/local_translations_loader.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:play_spot_dashboard/core/error/failures.dart';
import 'package:play_spot_dashboard/features/rooms/domain/repositories/room_repository.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_activity_pricing.dart';
import 'package:play_spot_dashboard/features/rooms/data/models/room_activity_pricing_model.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_activity_pricing_cubit.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/widgets/room_activity_pricing_dialog.dart';

class _Repository extends Mock implements RoomRepository {}

const entry = RoomActivityRate(
  id: 'cards',
  label: 'كوتشينة ونشاط باسم طويل للتأكد من العرض',
  enabled: true,
  overrideMinor: 6000,
  singleRate: 60,
  priceSource: 'override',
);
const pricing = RoomActivityPricing(
  roomId: 'room',
  mode: 'mixed',
  canConfigure: true,
  activities: [entry],
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  test(
    'read DTO preserves inherited and override minor units and rejects another room',
    () {
      final raw = {
        'room_id': 'room',
        'mode': 'mixed',
        'can_configure': true,
        'activities': [
          {
            'activity_id': 'cards',
            'label': 'Cards',
            'enabled': true,
            'hourly_rate_minor': 6000,
            'base_hourly_rate_single': 60,
            'price_source': 'override',
          },
        ],
      };
      expect(
        decodeRoomActivityPricing(raw, 'room').activities.single.overrideMinor,
        6000,
      );
      expect(
        () => decodeRoomActivityPricing(raw, 'foreign'),
        throwsFormatException,
      );
      expect(entry.copyWith(inherit: true).overrideMinor, isNull);
    },
  );
  test(
    'server permission denial clears the edit state and never reports saved',
    () async {
      final repo = _Repository();
      when(
        () => repo.getActivityPricing('room'),
      ).thenAnswer((_) async => const Right(pricing));
      when(
        () => repo.configureActivityPricing('room', 'mixed', any()),
      ).thenAnswer(
        (_) async => const Left(ServerFailure('activity_pricing_uncertain')),
      );
      final cubit = RoomActivityPricingCubit(repo, 'room');
      await cubit.load();
      await cubit.save('mixed', [entry]);
      expect(cubit.state.saved, isFalse);
      expect(cubit.state.pricing, isNull);
      expect(cubit.state.error, 'activity_pricing_uncertain');
      await cubit.close();
    },
  );
  test(
    'duplicate save is suppressed while waiting for canonical response',
    () async {
      final repo = _Repository(),
          pending = Completer<Either<Failure, RoomActivityPricing>>();
      when(
        () => repo.getActivityPricing('room'),
      ).thenAnswer((_) async => const Right(pricing));
      when(
        () => repo.configureActivityPricing('room', 'mixed', any()),
      ).thenAnswer((_) => pending.future);
      final cubit = RoomActivityPricingCubit(repo, 'room');
      await cubit.load();
      final first = cubit.save('mixed', [entry]);
      await cubit.save('mixed', [entry]);
      expect(cubit.state.saved, isFalse);
      pending.complete(const Right(pricing));
      await first;
      expect(cubit.state.saved, isTrue);
      verify(
        () => repo.configureActivityPricing('room', 'mixed', any()),
      ).called(1);
      await cubit.close();
    },
  );
  test('non-owner cannot submit pricing even when load succeeds', () async {
    final repo = _Repository();
    when(() => repo.getActivityPricing('room')).thenAnswer(
      (_) async => const Right(
        RoomActivityPricing(
          roomId: 'room',
          mode: 'unified',
          canConfigure: false,
          activities: [entry],
        ),
      ),
    );
    final cubit = RoomActivityPricingCubit(repo, 'room');
    await cubit.load();
    await cubit.save('mixed', [entry]);
    verifyNever(() => repo.configureActivityPricing(any(), any(), any()));
    await cubit.close();
  });
  test(
    'stale branch editor cannot submit rates or publish late success',
    () async {
      final repo = _Repository();
      var currentBranch = true;
      final pending = Completer<Either<Failure, RoomActivityPricing>>();
      when(
        () => repo.getActivityPricing('room'),
      ).thenAnswer((_) async => const Right(pricing));
      when(
        () => repo.configureActivityPricing('room', 'mixed', any()),
      ).thenAnswer((_) => pending.future);
      final cubit = RoomActivityPricingCubit(
        repo,
        'room',
        canAccess: () => currentBranch,
      );
      await cubit.load();
      final save = cubit.save('mixed', [entry]);
      currentBranch = false;
      pending.complete(const Right(pricing));
      await save;
      expect(cubit.state.saved, isFalse);
      await cubit.save('mixed', [entry]);
      verify(
        () => repo.configureActivityPricing('room', 'mixed', any()),
      ).called(1);
      await cubit.close();
    },
  );
  for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
    testWidgets(
      'pricing editor renders at narrow width, large text and $direction',
      (tester) async {
        tester.view.physicalSize = const Size(440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = _Repository();
        when(
          () => repo.getActivityPricing('room'),
        ).thenAnswer((_) async => const Right(pricing));
        await tester.pumpWidget(
          EasyLocalization(
            supportedLocales: const [Locale('ar'), Locale('en')],
            startLocale: direction == TextDirection.rtl
                ? const Locale('ar')
                : const Locale('en'),
            saveLocale: false,
            path: 'assets/translations',
            assetLoader: const LocalTranslationsLoader(),
            child: Builder(
              builder: (context) => MaterialApp(
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                home: MediaQuery(
                  data: const MediaQueryData(
                    textScaler: TextScaler.linear(1.6),
                  ),
                  child: Directionality(
                    textDirection: direction,
                    child: BlocProvider(
                      create: (_) => RoomActivityPricingCubit(repo, 'room'),
                      child: const Scaffold(body: RoomActivityPricingDialog()),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('activity-rate-cards')),
          findsOneWidget,
        );
        expect(find.text('60.00'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
