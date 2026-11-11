import '../../support/booking_test_access.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/features/analytics/presentation/widgets/quick_actions.dart';
import 'package:play_spot_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/add_booking_dialog.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_state.dart';
import 'package:play_spot_dashboard/features/permissions/domain/use_cases/get_role_permissions_use_case.dart';
import 'package:play_spot_dashboard/features/permissions/domain/use_cases/get_user_permissions_use_case.dart';
import 'package:play_spot_dashboard/features/permissions/domain/use_cases/update_role_permission_use_case.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import '../../support/local_translations_loader.dart';
import '../../support/mock_permissions_repository.dart';

class _Login extends Mock implements LoginCubit {}

class _Bookings extends Mock implements BookingCubit {}

class _Rooms extends Mock implements RoomCubit {}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  for (final language in ['ar', 'en']) {
    testWidgets(
      'quick booking keeps shell providers and selected B scope $language',
      (tester) async {
        final login = _Login(), bookings = _Bookings(), rooms = _Rooms();
        when(() => login.state).thenReturn(
          const LoginState(
            user: UserEntity(
              id: 'owner',
              email: '',
              name: '',
              role: UserRole.owner,
              loungeId: 'A',
            ),
          ),
        );
        when(() => login.stream).thenAnswer((_) => const Stream.empty());
        when(
          () => bookings.state,
        ).thenReturn(const BookingState(selectedDurationMinutes: 60));
        when(() => bookings.stream).thenAnswer((_) => const Stream.empty());
        when(() => bookings.updateSelectedDuration(any())).thenReturn(null);
        when(() => rooms.state).thenReturn(const RoomState(loungeId: 'B'));
        when(() => rooms.stream).thenAnswer((_) => const Stream.empty());
        final repo = MockPermissionsRepository();
        when(
          () => repo.getUserPermissions(loungeId: 'B'),
        ).thenAnswer((_) async => const Right([bookingPermission]));
        final permissions = PermissionsCubit(
          getRolePermissionsUseCase: GetRolePermissionsUseCase(repo),
          getUserPermissionsUseCase: GetUserPermissionsUseCase(repo),
          updateRolePermissionUseCase: UpdateRolePermissionUseCase(repo),
        );
        await permissions.loadUserPermissions(
          'owner',
          loungeId: 'B',
          userId: 'owner',
        );
        await tester.pumpWidget(
          EasyLocalization(
            supportedLocales: const [Locale('ar'), Locale('en')],
            startLocale: Locale(language),
            saveLocale: false,
            path: 'assets/translations',
            assetLoader: const LocalTranslationsLoader(),
            child: ScreenUtilInit(
              designSize: const Size(1440, 900),
              builder: (context, _) => MaterialApp(
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                home: MultiBlocProvider(
                  providers: [
                    BlocProvider<LoginCubit>.value(value: login),
                    BlocProvider<BookingCubit>.value(value: bookings),
                    BlocProvider<RoomCubit>.value(value: rooms),
                    BlocProvider<PermissionsCubit>.value(value: permissions),
                  ],
                  child: Navigator(
                    onGenerateRoute: (_) => MaterialPageRoute<void>(
                      builder: (_) => const Scaffold(body: QuickActionsCard()),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.newBooking));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          tester
              .widget<AddBookingDialog>(find.byType(AddBookingDialog))
              .loungeId,
          'B',
        );
        final context = tester.element(find.byType(AddBookingDialog));
        expect(context.read<BookingCubit>(), same(bookings));
        expect(context.read<RoomCubit>(), same(rooms));
        await tester.pumpWidget(const SizedBox());
        await permissions.close();
      },
    );
  }
}
