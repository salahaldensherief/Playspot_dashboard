import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:play_spot_dashboard/features/bookings/domain/repositories/booking_repository.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/add_booking_dialog.dart';
import 'package:play_spot_dashboard/features/permissions/data/models/permission_item_model.dart';
import 'package:play_spot_dashboard/features/permissions/domain/use_cases/get_role_permissions_use_case.dart';
import 'package:play_spot_dashboard/features/permissions/domain/use_cases/get_user_permissions_use_case.dart';
import 'package:play_spot_dashboard/features/permissions/domain/use_cases/update_role_permission_use_case.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/local_translations_loader.dart';
import '../../support/mock_permissions_repository.dart';

class _Login extends Mock implements LoginCubit {}

class _Bookings extends Mock implements BookingCubit {}

class _Repository extends Mock implements BookingRepository {}

class _Booking extends Fake implements Booking {}

class _Shift extends Mock implements ShiftCubit {}

void main() {
  setUpAll(() async {
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(_Booking());
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  for (final language in ['ar', 'en']) {
    for (final mode in ['denied', 'error', 'stale']) {
      testWidgets('manual booking $mode $language', (tester) async {
        final login = _Login(),
            bookings = _Bookings(),
            repository = _Repository();
        final permissionRepo = MockPermissionsRepository();
        final shifts = _Shift();
        when(() => shifts.stream).thenAnswer((_) => const Stream.empty());
        when(
          () => shifts.state,
        ).thenReturn(const ShiftState(status: ShiftStatus.active));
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
        when(() => bookings.stream).thenAnswer((_) => const Stream.empty());
        when(() => bookings.state).thenReturn(
          const BookingState(errorMessage: 'LOCAL_TEST_CREATE_DENIED'),
        );
        when(() => bookings.repository).thenReturn(repository);
        when(
          () => bookings.createBooking(any()),
        ).thenAnswer((_) async => false);
        for (final branch in ['A', 'B']) {
          when(
            () => permissionRepo.getUserPermissions(loungeId: branch),
          ).thenAnswer(
            (_) async => Right([
              PermissionItemModel(
                key: 'bookings.manage',
                nameAr: '',
                nameEn: '',
                descriptionAr: '',
                descriptionEn: '',
                category: '',
                isEnabled: mode != 'denied',
              ),
            ]),
          );
        }
        final permissions = PermissionsCubit(
          getRolePermissionsUseCase: GetRolePermissionsUseCase(permissionRepo),
          getUserPermissionsUseCase: GetUserPermissionsUseCase(permissionRepo),
          updateRolePermissionUseCase: UpdateRolePermissionUseCase(
            permissionRepo,
          ),
        );
        addTearDown(permissions.close);
        await permissions.loadUserPermissions(
          'cashier',
          loungeId: 'A',
          userId: 'cashier',
        );
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<LoginCubit>.value(value: login),
              BlocProvider<BookingCubit>.value(value: bookings),
              BlocProvider<PermissionsCubit>.value(value: permissions),
              BlocProvider<ShiftCubit>.value(value: shifts),
            ],
            child: EasyLocalization(
              supportedLocales: const [Locale('ar'), Locale('en')],
              startLocale: Locale(language),
              saveLocale: false,
              path: 'assets/translations',
              assetLoader: const LocalTranslationsLoader(),
              child: Builder(
                builder: (context) => ScreenUtilInit(
                  designSize: const Size(1440, 900),
                  builder: (context, _) => MaterialApp(
                    locale: context.locale,
                    supportedLocales: context.supportedLocales,
                    localizationsDelegates: context.localizationDelegates,
                    home: const Scaffold(
                      body: AddBookingDialog(
                        loungeId: 'A',
                        quickMode: true,
                        initialRoom: RoomEntity(
                          id: 'room',
                          loungeId: 'A',
                          nameAr: 'غرفة',
                          nameEn: 'Room',
                          isAvailable: true,
                          images: [],
                          featuresAr: [],
                          featuresEn: [],
                          pricePerHour: 100,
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
        final submit = tester
            .widgetList<AppButton>(find.byType(AppButton))
            .last;
        if (mode == 'denied') {
          expect(submit.onPressed, isNull);
          expect(
            find.text('booking_create_access_required'.tr()),
            findsOneWidget,
          );
        } else {
          expect(submit.onPressed, isNotNull);
          submit.onPressed!();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          if (mode == 'stale') {
            await permissions.loadUserPermissions(
              'cashier',
              loungeId: 'B',
              userId: 'cashier',
            );
            await permissions.loadUserPermissions(
              'cashier',
              loungeId: 'A',
              userId: 'cashier',
            );
          }
          await tester.tap(find.byType(FilledButton));
          await tester.pumpAndSettle();
          expect(
            find.text(
              mode == 'stale'
                  ? 'booking_create_access_required'.tr()
                  : 'LOCAL_TEST_CREATE_DENIED',
            ),
            findsOneWidget,
          );
        }
        if (mode == 'error') {
          verify(() => bookings.createBooking(any())).called(1);
        } else {
          verifyNever(() => bookings.createBooking(any()));
        }
        verifyNever(
          () => repository.verifyAndHoldSlot(
            roomId: any(named: 'roomId'),
            startTime: any(named: 'startTime'),
            endTime: any(named: 'endTime'),
            holdMinutes: any(named: 'holdMinutes'),
          ),
        );
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
