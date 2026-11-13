import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/bookings_cockpit_stats_bar.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_state.dart';
import '../../support/local_translations_loader.dart';

class _Bookings extends Mock implements BookingCubit {}

class _Shift extends Mock implements ShiftCubit {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  for (final language in ['en', 'ar']) {
    testWidgets('unpaid completion value is not labelled revenue ($language)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final bookings = _Bookings(), shift = _Shift();
      final now = DateTime.now();
      final booking = Booking(
        id: 'unpaid',
        userId: 'synthetic',
        loungeId: 'branch',
        roomId: 'room',
        date: now,
        startTime: '00:00',
        endTime: '01:00',
        status: BookingStatus.completed,
        totalPrice: 40,
      );
      when(() => bookings.state).thenReturn(BookingState(bookings: [booking]));
      when(() => bookings.stream).thenAnswer((_) => const Stream.empty());
      when(
        () => shift.state,
      ).thenReturn(const ShiftState(status: ShiftStatus.initial));
      when(() => shift.stream).thenAnswer((_) => const Stream.empty());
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
                  BlocProvider<BookingCubit>.value(value: bookings),
                  BlocProvider<ShiftCubit>.value(value: shift),
                ],
                child: Scaffold(
                  body: BookingsCockpitStatsBar(
                    loungeId: 'branch',
                    userLounge: null,
                    onNewBooking: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      // The live indicator intentionally repeats; wait for localization only.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.text(
          language == 'en'
              ? 'Displayed completed bookings value'
              : 'قيمة الحجوزات المنتهية المعروضة',
        ),
        findsOneWidget,
      );
      expect(
        find.text(language == 'en' ? 'Shift Revenue' : 'إيراد الوردية'),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
