import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:play_spot_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:play_spot_dashboard/features/permissions/domain/entities/permission_item_entity.dart';
import 'package:play_spot_dashboard/features/permissions/domain/use_cases/get_role_permissions_use_case.dart';
import 'package:play_spot_dashboard/features/permissions/domain/use_cases/get_user_permissions_use_case.dart';
import 'package:play_spot_dashboard/features/permissions/domain/use_cases/update_role_permission_use_case.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_state.dart';
import 'mock_permissions_repository.dart';

class _Login extends Mock implements LoginCubit {}

class _Shift extends Mock implements ShiftCubit {}

const bookingPermission = PermissionItemEntity(
  key: 'bookings.manage',
  nameAr: '',
  nameEn: '',
  category: '',
  descriptionAr: '',
  descriptionEn: '',
  isEnabled: true,
);

/// Supplies the authenticated branch permission context required by real dialogs.
/// Individual tests keep ownership of their BookingCubit and RoomCubit.
class BookingTestAccess {
  BookingTestAccess._(this.login, this.permissions, this.shift);
  final LoginCubit login;
  final PermissionsCubit permissions;
  final ShiftCubit shift;
  static Future<BookingTestAccess> create() async {
    final login = _Login(),
        shift = _Shift(),
        repo = MockPermissionsRepository();
    when(() => login.state).thenReturn(
      const LoginState(
        user: UserEntity(
          id: 'fixture-owner',
          email: '',
          name: '',
          role: UserRole.owner,
          loungeId: 'lounge',
        ),
      ),
    );
    when(() => login.stream).thenAnswer((_) => const Stream.empty());
    when(
      () => shift.state,
    ).thenReturn(const ShiftState(status: ShiftStatus.initial));
    when(() => shift.stream).thenAnswer((_) => const Stream.empty());
    when(
      () => repo.getUserPermissions(loungeId: 'lounge'),
    ).thenAnswer((_) async => const Right([bookingPermission]));
    final permissions = PermissionsCubit(
      getRolePermissionsUseCase: GetRolePermissionsUseCase(repo),
      getUserPermissionsUseCase: GetUserPermissionsUseCase(repo),
      updateRolePermissionUseCase: UpdateRolePermissionUseCase(repo),
    );
    await permissions.loadUserPermissions(
      'owner',
      loungeId: 'lounge',
      userId: 'fixture-owner',
    );
    return BookingTestAccess._(login, permissions, shift);
  }

  Widget wrap(Widget child) => MultiBlocProvider(
    providers: [
      BlocProvider<LoginCubit>.value(value: login),
      BlocProvider<PermissionsCubit>.value(value: permissions),
      BlocProvider<ShiftCubit>.value(value: shift),
    ],
    child: child,
  );
  Future<void> close() => permissions.close();
}
