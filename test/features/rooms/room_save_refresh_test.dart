import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:play_spot_dashboard/core/error/failures.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'package:play_spot_dashboard/features/rooms/domain/repositories/room_repository.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_state.dart';
import 'room_branch_isolation_test.dart' show room, tick;

class _Rooms extends Mock implements RoomRepository {}

void main() {
  for (final update in [false, true]) {
    test(
      'confirmed ${update ? 'update' : 'create'} refreshes without realtime',
      () async {
        final repo = _Rooms();
        final a = room('A');
        when(() => repo.addRoom(a)).thenAnswer((_) async => const Right(null));
        when(
          () => repo.updateRoom(a),
        ).thenAnswer((_) async => const Right(null));
        when(
          () => repo.getRooms('A', forceRefresh: true),
        ).thenAnswer((_) async => Right([a, room('B')]));
        final cubit = RoomCubit(repo);
        expect(
          await (update ? cubit.updateRoom(a) : cubit.addNewRoom(a)),
          true,
        );
        expect(cubit.state.rooms, [a]);
        expect(cubit.state.status, RoomStatus.success);
        await cubit.close();
      },
    );
  }
  test(
    'late save refresh cannot overwrite a changed branch or newer realtime',
    () async {
      for (final switchBranch in [false, true]) {
        final repo = _Rooms();
        final a = room('A');
        final stream = StreamController<List<RoomEntity>>.broadcast();
        final refreshed = Completer<Either<Failure, List<RoomEntity>>>();
        when(() => repo.watchRooms('A')).thenAnswer((_) => stream.stream);
        when(() => repo.watchRooms('B')).thenAnswer((_) => stream.stream);
        when(() => repo.addRoom(a)).thenAnswer((_) async => const Right(null));
        when(
          () => repo.getRooms('A', forceRefresh: true),
        ).thenAnswer((_) => refreshed.future);
        final cubit = RoomCubit(repo);
        cubit.watchRooms('A');
        final pending = cubit.addNewRoom(a);
        await tick();
        if (switchBranch) cubit.watchRooms('B');
        stream.add([]);
        await tick();
        refreshed.complete(Right([a]));
        await pending;
        expect(cubit.state.rooms, isEmpty);
        expect(cubit.state.loungeId, switchBranch ? 'B' : 'A');
        await cubit.close();
        await stream.close();
      }
    },
  );
  test(
    'failed post-save refresh ends loading without an invented room',
    () async {
      final repo = _Rooms();
      final a = room('A');
      when(() => repo.addRoom(a)).thenAnswer((_) async => const Right(null));
      when(
        () => repo.getRooms('A', forceRefresh: true),
      ).thenAnswer((_) async => const Left(ServerFailure('offline')));
      final cubit = RoomCubit(repo);
      expect(await cubit.addNewRoom(a), true);
      expect(cubit.state.status, RoomStatus.failure);
      expect(cubit.state.rooms, isEmpty);
      await cubit.close();
    },
  );
}
