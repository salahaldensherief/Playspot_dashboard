import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/manual_payment_verification_dialog.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_state.dart';

class _MockBookingCubit extends Mock implements BookingCubit {}

class _MockLoginCubit extends Mock implements LoginCubit {}

class _MockShiftCubit extends Mock implements ShiftCubit {}

void main() {
  testWidgets(
    'M-01: failed manual payment RPC renders inline error inside dialog instead of hiding behind barrier',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final bookingCubit = _MockBookingCubit();
      final loginCubit = _MockLoginCubit();
      final shiftCubit = _MockShiftCubit();

      const actor = UserEntity(
        id: 'staff-1',
        email: 'cashier@example.invalid',
        name: 'Cashier',
        role: UserRole.cashier,
        loungeId: 'lounge-1',
        isActive: true,
        isBanned: false,
      );

      when(() => bookingCubit.state).thenReturn(const BookingState());
      when(
        () => bookingCubit.stream,
      ).thenAnswer((_) => const Stream<BookingState>.empty());
      when(() => bookingCubit.close()).thenAnswer((_) async {});

      when(() => loginCubit.state).thenReturn(
        const LoginState(status: LoginStatus.authenticated, user: actor),
      );
      when(
        () => loginCubit.stream,
      ).thenAnswer((_) => const Stream<LoginState>.empty());
      when(() => loginCubit.close()).thenAnswer((_) async {});

      when(
        () => shiftCubit.state,
      ).thenReturn(const ShiftState(status: ShiftStatus.initial));
      when(
        () => shiftCubit.stream,
      ).thenAnswer((_) => const Stream<ShiftState>.empty());
      when(() => shiftCubit.close()).thenAnswer((_) async {});

      when(
        () => bookingCubit.approveManualBooking('booking-err-1', 'staff-1'),
      ).thenThrow(Exception('RPC_FAILURE_BOOKING_LOCKED'));

      final booking = Booking(
        id: 'booking-err-1',
        userId: 'user-1',
        roomId: 'room-1',
        loungeId: 'lounge-1',
        date: DateTime(2026, 12, 10),
        startTime: '18:00:00',
        endTime: '20:00:00',
        durationMinutes: 120,
        totalPrice: 200,
        status: BookingStatus.pending,
        paymentStatus: PaymentStatus.unpaid,
        roomName: 'VIP Room',
        userName: 'Customer',
        senderWalletPhone: '01099887766',
      );

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(1280, 900),
          builder: (_, _) => MaterialApp(
            theme: PlaySpotTheme.dark,
            home: Scaffold(
              body: MultiBlocProvider(
                providers: [
                  BlocProvider<BookingCubit>.value(value: bookingCubit),
                  BlocProvider<LoginCubit>.value(value: loginCubit),
                  BlocProvider<ShiftCubit>.value(value: shiftCubit),
                ],
                child: ManualPaymentVerificationDialog(
                  booking: booking,
                  receiptUrlResolver: (_) async => null,
                  contractLoader: (_) async => {
                    'deposit_required': false,
                    'deposit_paid': false,
                    'deposit_amount': 0,
                    'confirmation_status': 'pending',
                    'status': 'pending',
                    'total_price': 200,
                    'payment_status': 'unpaid',
                    'payment_method': 'manual_transfer',
                    'selected_activity_id': null,
                    'pricing_snapshot': null,
                    'transaction_reference': 'TXN-CASHIER-9988',
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // M-03: Customer's transfer reference is shown alongside sender wallet phone
      expect(find.text('01099887766'), findsOneWidget);
      expect(find.text('TXN-CASHIER-9988'), findsOneWidget);

      // Tap Approve button inside dialog
      await tester.tap(find.text('approve_manual_booking'));
      await tester.pumpAndSettle();

      // Confirm in AppDialog.confirm
      await tester.tap(find.text('approve_manual_booking').last);
      await tester.pumpAndSettle();

      // Dialog stays open and displays inline error strip inside the dialog
      expect(find.byType(ManualPaymentVerificationDialog), findsOneWidget);
      expect(
        find.byKey(const Key('manual_payment_inline_error')),
        findsOneWidget,
      );
      expect(find.text(AppStrings.actionFailed), findsOneWidget);
      verify(
        () => bookingCubit.approveManualBooking('booking-err-1', 'staff-1'),
      ).called(1);
    },
  );
}
