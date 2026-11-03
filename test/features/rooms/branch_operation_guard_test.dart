import 'package:dartz/dartz.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:play_spot_dashboard/core/utils/operational_branch.dart';
import 'package:play_spot_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:play_spot_dashboard/features/permissions/data/models/permission_item_model.dart';
import 'package:play_spot_dashboard/features/permissions/domain/use_cases/get_role_permissions_use_case.dart';
import 'package:play_spot_dashboard/features/permissions/domain/use_cases/get_user_permissions_use_case.dart';
import 'package:play_spot_dashboard/features/permissions/domain/use_cases/update_role_permission_use_case.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import '../../support/mock_permissions_repository.dart';

class _Login extends Mock implements LoginCubit {}

void main() {
  testWidgets(
    'selected permission branch wins over profile; old edit remains invalid after A→B→A',
    (tester) async {
      final repo = MockPermissionsRepository();
      for (final id in ['A', 'B']) {
        when(() => repo.getUserPermissions(loungeId: id)).thenAnswer(
          (_) async => Right([
            PermissionItemModel(
              key: 'rooms_manage',
              nameAr: '',
              nameEn: '',
              descriptionAr: '',
              descriptionEn: '',
              category: '',
              isEnabled: true,
            ),
          ]),
        );
      }
      final permissions = PermissionsCubit(
        getRolePermissionsUseCase: GetRolePermissionsUseCase(repo),
        getUserPermissionsUseCase: GetUserPermissionsUseCase(repo),
        updateRolePermissionUseCase: UpdateRolePermissionUseCase(repo),
      );
      final login = _Login();
      when(() => login.stream).thenAnswer((_) => const Stream.empty());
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
      await permissions.loadUserPermissions(
        'owner',
        loungeId: 'A',
        userId: 'owner',
      );
      late BuildContext scope;
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<LoginCubit>.value(value: login),
            BlocProvider<PermissionsCubit>.value(value: permissions),
          ],
          child: Builder(
            builder: (context) {
              scope = context;
              return const SizedBox();
            },
          ),
        ),
      );
      final editA = BranchOperationGuard.capture(scope, 'A');
      expect(editA.canManageRooms, isTrue);
      final loadB = permissions.loadUserPermissions(
        'owner',
        loungeId: 'B',
        userId: 'owner',
      );
      expect(editA.canManageRooms, isFalse);
      expect(scope.operationalLoungeId(), 'B');
      await loadB;
      final editB = BranchOperationGuard.capture(scope, 'B');
      expect(editB.canManageRooms, isTrue);
      expect(
        login.state.user!.loungeId,
        'A',
        reason: 'never rewrite recorded membership',
      );
      await permissions.loadUserPermissions(
        'owner',
        loungeId: 'A',
        userId: 'owner',
      );
      expect(editA.canManageRooms, isFalse);
      expect(editB.canManageRooms, isFalse);
      expect(BranchOperationGuard.capture(scope, 'A').canManageRooms, isTrue);
      when(() => login.state).thenReturn(const LoginState());
      expect(BranchOperationGuard.capture(scope, 'A').canManageRooms, isFalse);
      await tester.pumpWidget(const SizedBox());
      await permissions.close();
    },
  );
}
