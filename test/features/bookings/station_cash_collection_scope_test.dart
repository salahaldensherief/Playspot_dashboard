import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:play_spot_dashboard/features/analytics/presentation/dashboard_cubit.dart';
import 'package:play_spot_dashboard/features/analytics/presentation/dashboard_state.dart';
import 'package:play_spot_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/station_control_drawer.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_state.dart';
import 'package:play_spot_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:play_spot_dashboard/features/requests/presentation/client_requests_state.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:play_spot_dashboard/features/shifts/domain/entities/shift_entity.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_state.dart';
import '../../support/local_translations_loader.dart';

class _Dashboard extends Mock implements DashboardCubit {}

class _Bookings extends Mock implements BookingCubit {}

class _Login extends Mock implements LoginCubit {}

class _Permissions extends Mock implements PermissionsCubit {}

class _Requests extends Mock implements ClientRequestsCubit {}

class _Rooms extends Mock implements RoomCubit {}

class _Shifts extends Mock implements ShiftCubit {}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  for (final language in ['ar', 'en']) {
    testWidgets('root station dialog retains cashier shift $language', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1400, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final dashboard = _Dashboard(), bookings = _Bookings(), login = _Login();
      final permissions = _Permissions(), requests = _Requests();
      final rooms = _Rooms(), shifts = _Shifts();
      when(() => rooms.stream).thenAnswer((_) => const Stream.empty());
      final booking = Booking(
        id: 'booking',
        userId: 'customer',
        loungeId: 'A',
        roomId: 'room',
        date: DateTime(2026),
        startTime: '12:00',
        endTime: '13:00',
        status: BookingStatus.completed,
        paymentMethod: 'cash',
        paymentStatus: PaymentStatus.unpaid,
        totalPrice: 100,
      );
      when(() => dashboard.state).thenReturn(const DashboardState());
      when(() => dashboard.stream).thenAnswer((_) => const Stream.empty());
      when(() => bookings.state).thenReturn(
        BookingState(status: BookingStatusState.success, bookings: [booking]),
      );
      when(() => bookings.stream).thenAnswer((_) => const Stream.empty());
      when(() => login.state).thenReturn(
        const LoginState(
          user: UserEntity(
            id: 'cashier',
            email: '',
            name: '',
            role: UserRole.cashier,
            loungeId: 'A',
          ),
        ),
      );
      when(() => login.stream).thenAnswer((_) => const Stream.empty());
      when(
        () => permissions.state,
      ).thenReturn(const PermissionsState(status: PermissionsStatus.success));
      when(() => permissions.stream).thenAnswer((_) => const Stream.empty());
      when(
        () => permissions.hasPermission(
          'billing_checkout',
          userRole: 'cashier',
          userId: 'cashier',
        ),
      ).thenReturn(true);
      when(() => requests.state).thenReturn(const ClientRequestsState());
      when(() => requests.stream).thenAnswer((_) => const Stream.empty());
      when(() => shifts.state).thenReturn(
        ShiftState(
          status: ShiftStatus.active,
          activeShift: ShiftEntity(
            id: 'own-shift',
            loungeId: 'A',
            cashierId: 'cashier',
            startingCash: 0,
            status: 'open',
            startTime: DateTime(2026),
          ),
        ),
      );
      when(() => shifts.stream).thenAnswer((_) => const Stream.empty());
      when(
        () => bookings.confirmCashPayment('booking', shiftId: 'own-shift'),
      ).thenAnswer((_) async => true);
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('ar')],
          startLocale: Locale(language),
          saveLocale: false,
          path: 'assets/translations',
          assetLoader: const LocalTranslationsLoader(),
          child: ScreenUtilInit(
            designSize: const Size(1440, 900),
            builder: (context, child) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: MultiBlocProvider(
                providers: [
                  BlocProvider<DashboardCubit>.value(value: dashboard),
                  BlocProvider<BookingCubit>.value(value: bookings),
                  BlocProvider<LoginCubit>.value(value: login),
                  BlocProvider<PermissionsCubit>.value(value: permissions),
                  BlocProvider<ClientRequestsCubit>.value(value: requests),
                  BlocProvider<RoomCubit>.value(value: rooms),
                  BlocProvider<ShiftCubit>.value(value: shifts),
                ],
                child: Builder(
                  builder: (context) => Scaffold(
                    body: TextButton(
                      onPressed: () =>
                          StationControlDrawer.show(context, booking: booking),
                      child: const Text('Open station'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open station'));
      await tester.pumpAndSettle();
      final collect = find.text(
        language == 'en' ? 'Record cash collection' : 'تسجيل تحصيل نقدي',
      );
      await tester.ensureVisible(collect);
      await tester.tap(collect);
      await tester.pumpAndSettle();
      await tester.tap(find.text(language == 'en' ? 'Confirm' : 'تأكيد').last);
      await tester.pumpAndSettle();
      verify(
        () => bookings.confirmCashPayment('booking', shiftId: 'own-shift'),
      ).called(1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
