import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/auth/presentation/login/login_cubit.dart';
import '../../features/lounges/domain/entities/lounge.dart';
import '../../features/lounges/presentation/cubit/lounge_cubit.dart';
import '../../features/permissions/presentation/cubit/permissions_cubit.dart';

/// The permission context survives the router's access-loading transition.
/// A profile's home lounge is only the initial default, never a branch switch.
extension OperationalBranch on BuildContext {
  String? operationalLoungeId({bool watch = false}) {
    final login = watch ? this.watch<LoginCubit>() : read<LoginCubit>();
    final permissions = watch
        ? this.watch<PermissionsCubit>()
        : read<PermissionsCubit>();
    final user = login.state.user;
    if (user == null) return null;
    return permissions.accessLoungeIdFor(
      user.id,
      fallbackLoungeId: user.loungeId ?? login.state.userLounge?.id,
    );
  }

  Lounge? operationalLounge({bool watch = true}) {
    final id = operationalLoungeId(watch: watch);
    final branches =
        (watch ? this.watch<LoungeCubit>() : read<LoungeCubit>()).state.lounges;
    for (final branch in branches) {
      if (branch.id == id) return branch;
    }
    final initial = (watch ? this.watch<LoginCubit>() : read<LoginCubit>())
        .state
        .userLounge;
    return initial?.id == id ? initial : null;
  }
}

/// Capture before opening a dialog/awaiting input. A→B→A still invalidates it.
class BranchOperationGuard {
  final LoginCubit login;
  final PermissionsCubit permissions;
  final String loungeId;
  final String? userId;
  final int revision;

  BranchOperationGuard.capture(BuildContext context, this.loungeId)
    : login = context.read<LoginCubit>(),
      permissions = context.read<PermissionsCubit>(),
      userId = context.read<LoginCubit>().state.user?.id,
      revision = context.read<PermissionsCubit>().state.accessRevision;

  bool get canManageRooms => allows('rooms_manage');

  bool allows(String capability) {
    final user = login.state.user;
    return user != null &&
        user.id == userId &&
        permissions.state.accessRevision == revision &&
        permissions.hasLoadedAccess(user.role.name, user.id, loungeId) &&
        permissions.hasPermission(
          capability,
          userRole: user.role.name,
          userId: user.id,
        );
  }
}
