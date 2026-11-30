import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/features/bookings/data/models/booking_model.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/booking_details_financial_summary.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/session_financial_summary.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../support/local_translations_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  Widget buildHost({required String lang, required Widget child}) {
    return EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      startLocale: Locale(lang),
      saveLocale: false,
      path: 'assets/translations',
      assetLoader: const LocalTranslationsLoader(),
      child: ScreenUtilInit(
        designSize: const Size(1440, 900),
        builder: (context, _) => MaterialApp(
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
  }

  Booking makeBooking({
    BookingStatus status = BookingStatus.inProgress,
    PaymentStatus paymentStatus = PaymentStatus.unpaid,
    double totalPrice = 100.0,
    bool isOpenTime = false,
    bool confirmed = false,
    int? netMinor,
    int? grossMinor,
    int? refundedMinor,
    int? dueMinor,
  }) {
    return Booking(
      id: 'b-test',
      userId: 'u-test',
      loungeId: 'l-test',
      roomId: 'r-test',
      date: DateTime(2026, 11, 30),
      startTime: '14:00',
      endTime: '15:00',
      status: status,
      paymentStatus: paymentStatus,
      totalPrice: totalPrice,
      isOpenTime: isOpenTime,
      financialAmountsConfirmed: confirmed,
      netCollectedMinor: netMinor,
      grossCollectedMinor: grossMinor,
      totalRefundedMinor: refundedMinor,
      balanceDueMinor: dueMinor,
    );
  }

  test(
    'BookingModel.fromJson maps confirmed amounts and never infers unconfirmed paid rows',
    () {
      final confirmedDeposit = BookingModel.fromJson({
        'id': 'b-1',
        'user_id': 'u-1',
        'lounge_id': 'l-1',
        'room_id': 'r-1',
        'date': '2026-11-30',
        'start_time': '14:00:00',
        'end_time': '15:00:00',
        'status': 'in_progress',
        'payment_status': 'partial',
        'total_price': 100.0,
        'financial_amounts_confirmed': true,
        'net_collected_minor': 3000,
        'gross_collected_minor': 3000,
        'total_refunded_minor': 0,
        'balance_due_minor': 7000,
      });
      expect(confirmedDeposit.financialAmountsConfirmed, isTrue);
      expect(confirmedDeposit.confirmedCollectedAmount, 30.0);
      expect(confirmedDeposit.confirmedBalanceDueAmount, 70.0);
      expect(confirmedDeposit.confirmedRefundedAmount, isNull);

      final unconfirmedLegacyPaid = BookingModel.fromJson({
        'id': 'b-legacy',
        'user_id': 'u-1',
        'lounge_id': 'l-1',
        'room_id': 'r-1',
        'date': '2026-11-09',
        'start_time': '15:00:00',
        'end_time': '17:00:00',
        'status': 'completed',
        'payment_status': 'paid',
        'total_price': 180.0,
        'financial_amounts_confirmed': false,
        'net_collected_minor': null,
        'balance_due_minor': null,
      });
      expect(unconfirmedLegacyPaid.financialAmountsConfirmed, isFalse);
      expect(unconfirmedLegacyPaid.confirmedCollectedAmount, isNull);
      expect(unconfirmedLegacyPaid.confirmedBalanceDueAmount, isNull);
    },
  );

  for (final lang in ['en', 'ar']) {
    testWidgets(
      'SessionFinancialSummary renders confirmed deposit, refund, running open-time, loading, and unconfirmed legacy paid ($lang)',
      (tester) async {
        // 1. Confirmed deposit / partial payment
        final partial = makeBooking(
          paymentStatus: PaymentStatus.partial,
          totalPrice: 100,
          confirmed: true,
          netMinor: 3000,
          grossMinor: 3000,
          refundedMinor: 0,
          dueMinor: 7000,
        );
        await tester.pumpWidget(
          buildHost(
            lang: lang,
            child: SessionFinancialSummary(booking: partial),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('30.00 ${AppStrings.egp}'), findsOneWidget);
        expect(find.text('70.00 ${AppStrings.egp}'), findsOneWidget);

        // 2. Partial refund case
        final partialRefund = makeBooking(
          status: BookingStatus.completed,
          paymentStatus: PaymentStatus.partial,
          totalPrice: 70,
          confirmed: true,
          grossMinor: 7000,
          refundedMinor: 2000,
          netMinor: 5000,
          dueMinor: 2000,
        );
        await tester.pumpWidget(
          buildHost(
            lang: lang,
            child: SessionFinancialSummary(booking: partialRefund),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('50.00 ${AppStrings.egp}'), findsOneWidget);
        expect(find.text('20.00 ${AppStrings.egp}'), findsNWidgets(2));

        // 3. Running open-time: due shows awaitingFinal, not 0 or guessed total
        final openRunning = makeBooking(
          status: BookingStatus.inProgress,
          isOpenTime: true,
          totalPrice: 0,
          confirmed: true,
          netMinor: 0,
          dueMinor: null,
        );
        await tester.pumpWidget(
          buildHost(
            lang: lang,
            child: SessionFinancialSummary(booking: openRunning),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('0.00 ${AppStrings.egp}'), findsOneWidget);
        expect(find.text('cashier.awaitingFinal'.tr()), findsNWidgets(2));

        // 4. Unconfirmed legacy paid: NEVER shows 180.00 as collected
        final legacyPaid = makeBooking(
          status: BookingStatus.completed,
          paymentStatus: PaymentStatus.paid,
          totalPrice: 180,
          confirmed: false,
        );
        await tester.pumpWidget(
          buildHost(
            lang: lang,
            child: SessionFinancialSummary(booking: legacyPaid),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('cashier.unavailable'.tr()), findsNWidgets(2));

        // 5. Loading state shows placeholder instead of paid
        await tester.pumpWidget(
          buildHost(
            lang: lang,
            child: SessionFinancialSummary(
              booking: legacyPaid,
              isLoadingAmounts: true,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('...'), findsNWidgets(2));
      },
    );

    testWidgets(
      'BookingDetailsFinancialSummary renders server-confirmed collected/due and hides guessed paid ($lang)',
      (tester) async {
        final fullPaid = makeBooking(
          status: BookingStatus.completed,
          paymentStatus: PaymentStatus.paid,
          totalPrice: 90,
          confirmed: true,
          grossMinor: 9000,
          refundedMinor: 0,
          netMinor: 9000,
          dueMinor: 0,
        );
        await tester.pumpWidget(
          buildHost(
            lang: lang,
            child: BookingDetailsFinancialSummary(booking: fullPaid),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('90.00 ${AppStrings.egp}'), findsOneWidget);
        expect(find.text('0.00 ${AppStrings.egp}'), findsOneWidget);
      },
    );
  }
}
