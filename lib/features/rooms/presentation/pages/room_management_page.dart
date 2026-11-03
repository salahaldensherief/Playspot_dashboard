import 'package:play_spot_dashboard/core/utils/operational_branch.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_state.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/layouts/dashboard_layout.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:play_spot_dashboard/features/categories/presentation/categories/category_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/room_cubit.dart';
import '../widgets/room_management_header.dart';
import '../widgets/room_table_section.dart';

class RoomManagementPage extends StatefulWidget {
  const RoomManagementPage({super.key});

  @override
  State<RoomManagementPage> createState() => _RoomManagementPageState();
}

class _RoomManagementPageState extends State<RoomManagementPage> {
  String? _loadedLoungeId;

  void _checkAndLoadRooms(BuildContext context, String loungeId) {
    if (!mounted || context.operationalLoungeId() != loungeId) return;
    if (loungeId.isNotEmpty && _loadedLoungeId != loungeId) {
      _loadedLoungeId = loungeId;
      context.read<RoomCubit>().watchRooms(loungeId);
      context.read<RoomCubit>().loadSpaceTypes();
      if (context.read<CategoryCubit>().state.activityTypes.isEmpty) {
        context.read<CategoryCubit>().loadCategories();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final loungeId = context.operationalLoungeId() ?? '';
      _checkAndLoadRooms(context, loungeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocListener<PermissionsCubit, PermissionsState>(
      listenWhen: (prev, curr) => prev.loungeId != curr.loungeId,
      listener: (context, permissionState) {
        final loungeId = context.operationalLoungeId() ?? '';
        _checkAndLoadRooms(context, loungeId);
      },
      child: BlocBuilder<LoginCubit, LoginState>(
        builder: (context, loginState) {
          final loungeId = context.operationalLoungeId(watch: true) ?? '';

          if (loungeId.isNotEmpty && _loadedLoungeId != loungeId) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _checkAndLoadRooms(context, loungeId);
            });
          }

          return DashboardLayout(
            title: AppStrings.rooms,
            activeRoute: 'Rooms',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RoomManagementHeader(loungeId: loungeId),
                SizedBox(height: 32.h),
                RoomTableSection(loungeId: loungeId),
              ],
            ),
          );
        },
      ),
    );
  }
}
