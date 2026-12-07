import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:play_spot_dashboard/core/error/failures.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'package:play_spot_dashboard/features/rooms/domain/repositories/room_repository.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_state.dart';

class _Rooms extends Mock implements RoomRepository {}

RoomEntity room(String branch) => RoomEntity(
  id: 'room-$branch',
  loungeId: branch,
  nameAr: 'غرفة $branch',
  nameEn: 'Room $branch',
  isAvailable: true,
  images: const [],
  featuresAr: const [],
  featuresEn: const [],
);
Future<void> tick() => Future<void>.delayed(Duration.zero);

void main() {
  test(
    'A → B clears A immediately; empty B is successful; foreign rows discarded',
    () async {
      final repo = _Rooms();
      final a = StreamController<List<RoomEntity>>();
      final b = StreamController<List<RoomEntity>>();
      when(() => repo.watchRooms('A')).thenAnswer((_) => a.stream);
      when(() => repo.watchRooms('B')).thenAnswer((_) => b.stream);
      final cubit = RoomCubit(repo);
      cubit.watchRooms('A');
      a.add([room('A')]);
      await tick();
      expect(cubit.state.rooms.single.loungeId, 'A');
      cubit.watchRooms('B');
      expect(cubit.state.status, RoomStatus.loading);
      expect(cubit.state.rooms, isEmpty);
      expect(cubit.state.loungeId, 'B');
      a.add([room('A')]);
      b.add([]);
      await tick();
      expect(cubit.state.status, RoomStatus.success);
      expect(cubit.state.rooms, isEmpty);
      b.add([room('A'), room('B')]);
      await tick();
      expect(cubit.state.rooms.map((r) => r.loungeId), ['B']);
      expect(await cubit.updateRoom(room('A')), isFalse);
      verifyNever(() => repo.updateRoom(room('A')));
      await cubit.close();
      await a.close();
      await b.close();
    },
  );

  test('late fallback A cannot overwrite B or a newer A generation', () async {
    final repo = _Rooms();
    final a = StreamController<List<RoomEntity>>.broadcast();
    final b = StreamController<List<RoomEntity>>.broadcast();
    final fallback = Completer<Either<Failure, List<RoomEntity>>>();
    when(() => repo.watchRooms('A')).thenAnswer((_) => a.stream);
    when(() => repo.watchRooms('B')).thenAnswer((_) => b.stream);
    when(() => repo.getRooms('A')).thenAnswer((_) => fallback.future);
    final cubit = RoomCubit(repo);
    cubit.watchRooms('A');
    a.addError(StateError('disconnected'));
    await tick();
    cubit.watchRooms('B');
    b.add([room('B')]);
    await tick();
    cubit.watchRooms('A');
    a.add([]);
    await tick();
    fallback.complete(Right([room('A')]));
    await tick();
    expect(cubit.state.loungeId, 'A');
    expect(cubit.state.rooms, isEmpty);
    await cubit.close();
    await a.close();
    await b.close();
  });

  test('late failed mutation A does not restore A rows into B', () async {
    final repo = _Rooms();
    final a = StreamController<List<RoomEntity>>();
    final b = StreamController<List<RoomEntity>>();
    final mutation = Completer<Either<Failure, void>>();
    when(() => repo.watchRooms('A')).thenAnswer((_) => a.stream);
    when(() => repo.watchRooms('B')).thenAnswer((_) => b.stream);
    when(
      () => repo.updateRoomStatus('room-A', RoomStatusEnum.occupied),
    ).thenAnswer((_) => mutation.future);
    final cubit = RoomCubit(repo);
    cubit.watchRooms('A');
    a.add([room('A')]);
    await tick();
    final pending = cubit.toggleWalkInStatus(
      'room-A',
      RoomStatusEnum.available,
    );
    cubit.watchRooms('B');
    b.add([room('B')]);
    await tick();
    mutation.complete(const Left(ServerFailure('denied')));
    await pending;
    expect(cubit.state.loungeId, 'B');
    expect(cubit.state.rooms.single.loungeId, 'B');
    expect(cubit.state.status, RoomStatus.success);
    await cubit.close();
    await a.close();
    await b.close();
  });
}
