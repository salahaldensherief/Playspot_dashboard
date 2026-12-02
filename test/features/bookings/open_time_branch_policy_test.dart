import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/room_occupancy_available_section.dart';
import 'package:play_spot_dashboard/features/lounges/domain/entities/lounge.dart';
import 'package:play_spot_dashboard/features/lounges/presentation/cubit/lounge_cubit.dart';
import 'package:play_spot_dashboard/features/lounges/presentation/cubit/lounge_state.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_entity.dart';
import '../../support/local_translations_loader.dart';

class _Login extends Mock implements LoginCubit {}

class _Lounges extends Mock implements LoungeCubit {}

class _Permissions extends Mock implements PermissionsCubit {}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  for (final scenario in [
    (enabled: true, stale: false),
    (enabled: false, stale: false),
    (enabled: true, stale: true),
  ]) {
    testWidgets('Open Time uses selected branch policy $scenario', (
      tester,
    ) async {
      Lounge branch(String id, bool enabled) => Lounge(
        id: id,
        name: id,
        imageUrl: '',
        opensAt: '00:00',
        closesAt: '23:59',
        allowOpenTimeSessions: enabled,
      );
      final login = _Login();
      final lounges = _Lounges();
      final permissions = _Permissions();
      when(() => login.state).thenReturn(
        LoginState(
          user: const UserEntity(
            id: 'actor',
            email: 'synthetic@example.invalid',
            name: 'Synthetic',
            role: UserRole.cashier,
            loungeId: 'home',
          ),
          userLounge: branch('home', !scenario.enabled),
        ),
      );
      when(() => login.stream).thenAnswer((_) => const Stream.empty());
      when(
        () => lounges.state,
      ).thenReturn(LoungeState(lounges: [branch('branch', scenario.enabled)]));
      when(() => lounges.stream).thenAnswer((_) => const Stream.empty());
      when(() => permissions.stream).thenAnswer((_) => const Stream.empty());
      when(
        () => permissions.accessLoungeIdFor('actor', fallbackLoungeId: 'home'),
      ).thenReturn('branch');
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en')],
          startLocale: const Locale('en'),
          saveLocale: false,
          path: 'assets/translations',
          assetLoader: const LocalTranslationsLoader(),
          child: ScreenUtilInit(
            designSize: const Size(1440, 900),
            builder: (context, _) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: Scaffold(
                body: MultiBlocProvider(
                  providers: [
                    BlocProvider<LoginCubit>.value(value: login),
                    BlocProvider<LoungeCubit>.value(value: lounges),
                    BlocProvider<PermissionsCubit>.value(value: permissions),
                  ],
                  child: SizedBox(
                    width: 500,
                    child: RoomOccupancyAvailableSection(
                      loungeId: scenario.stale ? 'home' : 'branch',
                      room: RoomEntity(
                        id: 'room',
                        loungeId: scenario.stale ? 'home' : 'branch',
                        nameAr: 'غرفة',
                        nameEn: 'Room',
                        hourlyRateSingle: 80,
                        hourlyRateMulti: 80,
                        isAvailable: true,
                        images: const [],
                        featuresAr: const [],
                        featuresEn: const [],
                        openTimeEnabled: true,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final button = tester.widget<AppButton>(
        find.widgetWithText(AppButton, AppStrings.openTime),
      );
      expect(
        button.onPressed,
        scenario.enabled && !scenario.stale ? isNotNull : isNull,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
