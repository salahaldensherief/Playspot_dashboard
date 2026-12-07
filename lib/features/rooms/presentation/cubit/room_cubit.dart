import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:play_spot_dashboard/core/utils/realtime_watcher_mixin.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_state.dart';
import '../../domain/entities/room_entity.dart';
import '../../domain/repositories/room_repository.dart';

class RoomCubit extends Cubit<RoomState> with RealtimeWatcherMixin<RoomState> {
  final RoomRepository _repository;
  int _roomsRevision = 0;

  RoomCubit(this._repository) : super(const RoomState());

  Future<void> loadSpaceTypes() async {
    if (state.spaceTypesStatus == RoomStatus.loading) return;
    emit(state.copyWith(spaceTypesStatus: RoomStatus.loading));
    final result = await _repository.getSpaceTypes();
    if (isClosed) return;
    result.fold(
      (_) => emit(state.copyWith(spaceTypesStatus: RoomStatus.failure)),
      (types) => emit(
        state.copyWith(spaceTypes: types, spaceTypesStatus: RoomStatus.success),
      ),
    );
  }

  void watchRooms(String? loungeId, {bool forceRefresh = false}) {
    final cleanLoungeId = (loungeId != null && loungeId.trim().isNotEmpty)
        ? loungeId.trim()
        : null;
    if (cleanLoungeId == null) {
      cancelRealtimeSubscription();
      emit(
        RoomState(
          status: RoomStatus.failure,
          errorMessage: 'Lounge ID is required to watch rooms',
        ),
      );
      return;
    }

    if (isAlreadyWatching(cleanLoungeId, forceRefresh: forceRefresh)) {
      return;
    }

    final scopeChanged = watchedEntityId != cleanLoungeId;
    emit(
      state.copyWith(
        status: RoomStatus.loading,
        loungeId: cleanLoungeId,
        rooms: scopeChanged ? const [] : state.rooms,
        updatingRoomIds: scopeChanged ? const {} : state.updatingRoomIds,
      ),
    );
    startWatch<List<RoomEntity>>(
      entityId: cleanLoungeId,
      stream: _repository.watchRooms(cleanLoungeId),
      onData: (rooms) {
        _roomsRevision++;
        emit(
          state.copyWith(
            status: RoomStatus.success,
            rooms: rooms
                .where((room) => room.loungeId == cleanLoungeId)
                .toList(),
          ),
        );
      },
      onError: (e) async {
        final generation = watchGeneration;
        final result = await _repository.getRooms(cleanLoungeId);
        if (!isCurrentWatch(generation)) return;
        result.fold(
          (failure) => emit(
            state.copyWith(
              status: RoomStatus.failure,
              errorMessage: failure.message,
            ),
          ),
          (rooms) => emit(
            state.copyWith(
              status: RoomStatus.success,
              rooms: rooms
                  .where((room) => room.loungeId == cleanLoungeId)
                  .toList(),
            ),
          ),
        );
      },
    );
  }

  Future<void> toggleWalkInStatus(
    String roomId,
    RoomStatusEnum currentStatus,
  ) async {
    if (state.isRoomUpdating(roomId) || !_containsCurrentRoom(roomId)) return;
    final generation = watchGeneration;

    final newStatus = currentStatus == RoomStatusEnum.occupied
        ? RoomStatusEnum.available
        : RoomStatusEnum.occupied;

    final updatedUpdatingIds = Set<String>.from(state.updatingRoomIds)
      ..add(roomId);
    final previousRooms = List<RoomEntity>.from(state.rooms);
    final updatedRooms = state.rooms.map((room) {
      if (room.id == roomId) {
        return RoomEntity(
          id: room.id,
          loungeId: room.loungeId,
          nameAr: room.nameAr,
          nameEn: room.nameEn,
          descriptionAr: room.descriptionAr,
          descriptionEn: room.descriptionEn,
          activityNames: room.activityNames,
          activityIds: room.activityIds,
          spaceType: room.spaceType,
          spaceTypeId: room.spaceTypeId,
          maxCapacity: room.maxCapacity,
          hourlyRateSingle: room.hourlyRateSingle,
          hourlyRateMulti: room.hourlyRateMulti,
          extraControllerPrice: room.extraControllerPrice,
          isAvailable: newStatus == RoomStatusEnum.available,
          images: room.images,
          featuresAr: room.featuresAr,
          featuresEn: room.featuresEn,
          controllersCount: room.controllersCount,
          screenSize: room.screenSize,
          resourceType: room.resourceType,
          requiresScreen: room.requiresScreen,
          requiresControllers: room.requiresControllers,
          pricingModel: room.pricingModel,
          status: newStatus,
          hasOffer: room.hasOffer,
          offerTitle: room.offerTitle,
          offerTag: room.offerTag,
          activePromotionId: room.activePromotionId,
          openTimeEnabled: room.openTimeEnabled,
          openTimePricingMode: room.openTimePricingMode,
          openTimeCustomHourlyRate: room.openTimeCustomHourlyRate,
          openTimePriceMultiplier: room.openTimePriceMultiplier,
          openTimeMinimumMinutes: room.openTimeMinimumMinutes,
          openTimeRoundingMinutes: room.openTimeRoundingMinutes,
          openTimeMaxMinutes: room.openTimeMaxMinutes,
          openTimeBufferBeforeBookingMinutes:
              room.openTimeBufferBeforeBookingMinutes,
        );
      }
      return room;
    }).toList();

    emit(
      state.copyWith(rooms: updatedRooms, updatingRoomIds: updatedUpdatingIds),
    );

    final result = await _repository.updateRoomStatus(roomId, newStatus);

    if (!isCurrentWatch(generation)) return;

    final clearedUpdatingIds = Set<String>.from(state.updatingRoomIds)
      ..remove(roomId);

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            rooms: previousRooms,
            updatingRoomIds: clearedUpdatingIds,
            status: RoomStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      (_) {
        emit(state.copyWith(updatingRoomIds: clearedUpdatingIds));
      },
    );
  }

  Future<void> toggleRoomStatus(
    String roomId,
    RoomStatusEnum currentStatus,
  ) async {
    if (!_containsCurrentRoom(roomId)) return;
    final generation = watchGeneration;
    final newStatus = currentStatus == RoomStatusEnum.available
        ? RoomStatusEnum.maintenance
        : RoomStatusEnum.available;

    final result = await _repository.updateRoomStatus(roomId, newStatus);

    if (!isCurrentWatch(generation)) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: RoomStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) => null,
    );
  }

  bool _matchesCurrentBranch(RoomEntity room) =>
      watchedEntityId == null || watchedEntityId == room.loungeId;

  bool _containsCurrentRoom(String id) => state.rooms.any(
    (room) => room.id == id && room.loungeId == watchedEntityId,
  );

  Future<void> _refreshAfterSave(String loungeId, int generation) async {
    final revision = ++_roomsRevision;
    final result = await _repository.getRooms(loungeId, forceRefresh: true);
    if (!isCurrentWatch(generation) || revision != _roomsRevision) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: RoomStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (rooms) => emit(
        state.copyWith(
          status: RoomStatus.success,
          rooms: rooms.where((room) => room.loungeId == loungeId).toList(),
        ),
      ),
    );
  }

  Future<bool> addNewRoom(RoomEntity room) async {
    if (!_matchesCurrentBranch(room)) return false;
    final generation = watchGeneration;
    emit(state.copyWith(status: RoomStatus.loading));
    final result = await _repository.addRoom(room);

    if (!isCurrentWatch(generation)) return false;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: RoomStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) => null,
    );
    if (result.isRight()) await _refreshAfterSave(room.loungeId, generation);
    return result.isRight() && isCurrentWatch(generation);
  }

  Future<bool> updateRoom(RoomEntity room) async {
    if (!_matchesCurrentBranch(room)) return false;
    final generation = watchGeneration;
    emit(state.copyWith(status: RoomStatus.loading));
    final result = await _repository.updateRoom(room);

    if (!isCurrentWatch(generation)) return false;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: RoomStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) => null,
    );
    if (result.isRight()) await _refreshAfterSave(room.loungeId, generation);
    return result.isRight() && isCurrentWatch(generation);
  }

  Future<void> deleteRoom(String roomId) async {
    if (!_containsCurrentRoom(roomId)) return;
    final generation = watchGeneration;
    emit(state.copyWith(status: RoomStatus.loading));
    final result = await _repository.deleteRoom(roomId);

    if (!isCurrentWatch(generation)) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: RoomStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) => null,
    );
    if (result.isRight()) {
      await _refreshAfterSave(watchedEntityId!, generation);
    }
  }
}
