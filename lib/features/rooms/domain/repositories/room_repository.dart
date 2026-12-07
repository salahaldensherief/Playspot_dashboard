import 'package:dartz/dartz.dart';
import 'package:play_spot_dashboard/core/error/failures.dart';
import '../entities/room_entity.dart';
import '../entities/room_activity_pricing.dart';
import '../entities/room_space_type.dart';

abstract class RoomRepository {
  Future<Either<Failure, RoomActivityPricing>> getActivityPricing(
    String roomId,
  );
  Future<Either<Failure, RoomActivityPricing>> configureActivityPricing(
    String roomId,
    String mode,
    List<RoomActivityRate> entries,
  );
  Future<Either<Failure, List<RoomSpaceType>>> getSpaceTypes();
  Future<Either<Failure, List<RoomEntity>>> getRooms(
    String loungeId, {
    bool forceRefresh = false,
  });
  Stream<List<RoomEntity>> watchRooms(String loungeId);
  Future<Either<Failure, void>> updateRoomStatus(
    String roomId,
    RoomStatusEnum status,
  );
  Future<Either<Failure, void>> addRoom(RoomEntity room);
  Future<Either<Failure, void>> updateRoom(RoomEntity room);
  Future<Either<Failure, void>> deleteRoom(String roomId);
}
