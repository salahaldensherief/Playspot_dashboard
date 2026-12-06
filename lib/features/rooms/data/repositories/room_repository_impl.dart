import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/room_space_type.dart';
import '../../domain/entities/room_activity_pricing.dart';
import '../models/room_space_type_model.dart';
import 'package:play_spot_dashboard/core/error/failures.dart';
import 'package:play_spot_dashboard/core/services/local_cache_service.dart';
import 'package:play_spot_dashboard/core/utils/app_logger.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'package:play_spot_dashboard/features/rooms/domain/repositories/room_repository.dart';
import 'package:play_spot_dashboard/features/rooms/data/datasources/room_remote_data_source.dart';
import 'package:play_spot_dashboard/features/rooms/data/models/room_model.dart';

class RoomRepositoryImpl implements RoomRepository {
  final RoomRemoteDataSource _remoteSource;
  final LocalCacheService _localCacheService;

  RoomRepositoryImpl(this._remoteSource, this._localCacheService);

  @override
  Future<Either<Failure, RoomActivityPricing>> getActivityPricing(
    String roomId,
  ) async {
    try {
      return Right(await _remoteSource.getActivityPricing(roomId));
    } on Object catch (e, stack) {
      AppLogger.error(
        'RoomRepositoryImpl.getActivityPricing failed (roomId=$roomId)',
        e,
        stack,
      );
      return const Left(ServerFailure('activity_pricing_load_failed'));
    }
  }

  @override
  Future<Either<Failure, RoomActivityPricing>> configureActivityPricing(
    String roomId,
    String mode,
    List<RoomActivityRate> entries,
  ) async {
    try {
      return Right(
        await _remoteSource.configureActivityPricing(roomId, mode, entries),
      );
    } on Object catch (e, stack) {
      AppLogger.error(
        'RoomRepositoryImpl.configureActivityPricing failed (roomId=$roomId)',
        e,
        stack,
      );
      return const Left(ServerFailure('activity_pricing_uncertain'));
    }
  }

  @override
  Future<Either<Failure, List<RoomSpaceType>>> getSpaceTypes() async {
    const key = 'cache_room_space_types';
    try {
      final types = await _remoteSource.getSpaceTypes();
      await _localCacheService.setJson(
        key,
        types.map((type) => type.toJson()).toList(),
      );
      return Right(types);
    } on Object catch (error, stack) {
      AppLogger.warning(
        'RoomRepositoryImpl.getSpaceTypes failed',
        error,
        stack,
      );
      // Database/authorization failures must not be disguised as offline success.
      if (error is! PostgrestException) {
        final cached = _localCacheService.getJson(key);
        if (cached is List && cached.isNotEmpty) {
          try {
            return Right(
              cached
                  .map(
                    (row) => RoomSpaceTypeModel.fromJson(
                      Map<String, dynamic>.from(row as Map),
                    ),
                  )
                  .toList(),
            );
          } on Object catch (cacheErr, cacheStack) {
            AppLogger.warning(
              'RoomRepositoryImpl.getSpaceTypes malformed cache rejected',
              cacheErr,
              cacheStack,
            );
          }
        }
      }
      return Left(ServerFailure('room_space_types_unavailable'));
    }
  }

  @override
  Future<Either<Failure, List<RoomEntity>>> getRooms(
    String loungeId, {
    bool forceRefresh = false,
  }) async {
    final cacheKey = 'cache_rooms_$loungeId';
    try {
      if (!forceRefresh) {
        final cached = _localCacheService.getJson(cacheKey);
        if (cached is List && cached.isNotEmpty) {
          final cachedRooms = cached
              .map(
                (item) =>
                    RoomModel.fromJson(Map<String, dynamic>.from(item as Map)),
              )
              .map((m) => m as RoomEntity)
              .toList();
          _refreshRoomsInBackground(loungeId, cacheKey);
          return Right(cachedRooms);
        }
      }

      final rooms = await _remoteSource.getRooms(loungeId);
      final roomModels = rooms
          .map(
            (r) => RoomModel(
              id: r.id,
              loungeId: r.loungeId,
              nameAr: r.nameAr,
              nameEn: r.nameEn,
              descriptionAr: r.descriptionAr,
              descriptionEn: r.descriptionEn,
              activityNames: r.activityNames,
              activityIds: r.activityIds,
              spaceType: r.spaceType,
              spaceTypeId: r.spaceTypeId ?? '',
              maxCapacity: r.maxCapacity,
              hourlyRateSingle: r.hourlyRateSingle,
              hourlyRateMulti: r.hourlyRateMulti,
              extraControllerPrice: r.extraControllerPrice,
              isAvailable: r.isAvailable,
              images: r.images,
              featuresAr: r.featuresAr,
              featuresEn: r.featuresEn,
              controllersCount: r.controllersCount,
              screenSize: r.screenSize,
              resourceType: r.resourceType,
              requiresScreen: r.requiresScreen,
              requiresControllers: r.requiresControllers,
              pricingModel: r.pricingModel,
              status: r.status,
              openTimeEnabled: r.openTimeEnabled,
              openTimePricingMode: r.openTimePricingMode,
              openTimeCustomHourlyRate: r.openTimeCustomHourlyRate,
              openTimePriceMultiplier: r.openTimePriceMultiplier,
              openTimeMinimumMinutes: r.openTimeMinimumMinutes,
              openTimeRoundingMinutes: r.openTimeRoundingMinutes,
              openTimeMaxMinutes: r.openTimeMaxMinutes,
              openTimeBufferBeforeBookingMinutes:
                  r.openTimeBufferBeforeBookingMinutes,
            ),
          )
          .toList();

      await _localCacheService.setJson(
        cacheKey,
        roomModels.map((m) => m.toCacheJson()).toList(),
      );
      return Right(rooms);
    } on Object catch (e, stack) {
      AppLogger.error(
        'RoomRepositoryImpl.getRooms failed (loungeId=$loungeId)',
        e,
        stack,
      );
      if (forceRefresh) return const Left(ServerFailure('error'));
      final cached = _localCacheService.getJson(cacheKey);
      if (cached is List && cached.isNotEmpty) {
        final cachedRooms = cached
            .map(
              (item) =>
                  RoomModel.fromJson(Map<String, dynamic>.from(item as Map)),
            )
            .map((m) => m as RoomEntity)
            .toList();
        return Right(cachedRooms);
      }
      return Left(ServerFailure(e.toString()));
    }
  }

  void _refreshRoomsInBackground(String loungeId, String cacheKey) async {
    try {
      final rooms = await _remoteSource.getRooms(loungeId);
      final roomModels = rooms
          .map(
            (r) => RoomModel(
              id: r.id,
              loungeId: r.loungeId,
              nameAr: r.nameAr,
              nameEn: r.nameEn,
              descriptionAr: r.descriptionAr,
              descriptionEn: r.descriptionEn,
              activityNames: r.activityNames,
              activityIds: r.activityIds,
              spaceType: r.spaceType,
              spaceTypeId: r.spaceTypeId ?? '',
              maxCapacity: r.maxCapacity,
              hourlyRateSingle: r.hourlyRateSingle,
              hourlyRateMulti: r.hourlyRateMulti,
              extraControllerPrice: r.extraControllerPrice,
              isAvailable: r.isAvailable,
              images: r.images,
              featuresAr: r.featuresAr,
              featuresEn: r.featuresEn,
              controllersCount: r.controllersCount,
              screenSize: r.screenSize,
              resourceType: r.resourceType,
              requiresScreen: r.requiresScreen,
              requiresControllers: r.requiresControllers,
              pricingModel: r.pricingModel,
              status: r.status,
              openTimeEnabled: r.openTimeEnabled,
              openTimePricingMode: r.openTimePricingMode,
              openTimeCustomHourlyRate: r.openTimeCustomHourlyRate,
              openTimePriceMultiplier: r.openTimePriceMultiplier,
              openTimeMinimumMinutes: r.openTimeMinimumMinutes,
              openTimeRoundingMinutes: r.openTimeRoundingMinutes,
              openTimeMaxMinutes: r.openTimeMaxMinutes,
              openTimeBufferBeforeBookingMinutes:
                  r.openTimeBufferBeforeBookingMinutes,
            ),
          )
          .toList();

      await _localCacheService.setJson(
        cacheKey,
        roomModels.map((m) => m.toCacheJson()).toList(),
      );
    } on Object catch (e, stack) {
      AppLogger.warning(
        'RoomRepositoryImpl._refreshRoomsInBackground failed (loungeId=$loungeId)',
        e,
        stack,
      );
    }
  }

  @override
  Stream<List<RoomEntity>> watchRooms(String loungeId) {
    return _remoteSource.watchRooms(loungeId);
  }

  @override
  Future<Either<Failure, void>> updateRoomStatus(
    String roomId,
    RoomStatusEnum status,
  ) async {
    try {
      final String dbStatus = switch (status) {
        RoomStatusEnum.occupied => 'occupied',
        RoomStatusEnum.maintenance => 'maintenance',
        RoomStatusEnum.available => 'available',
      };
      await _remoteSource.updateRoomStatus(roomId, dbStatus);
      return const Right(null);
    } on Object catch (e, stack) {
      AppLogger.error(
        'RoomRepositoryImpl.updateRoomStatus failed (roomId=$roomId)',
        e,
        stack,
      );
      final key =
          e is PostgrestException && e.message == 'ROOM_HAS_ACTIVE_SESSION'
          ? 'room_has_active_session'
          : e is PostgrestException && e.code == '42501'
          ? 'room_operation_permission_denied'
          : 'room_operation_failed';
      return Left(ServerFailure(key));
    }
  }

  @override
  Future<Either<Failure, void>> addRoom(RoomEntity room) async {
    try {
      await _remoteSource.addRoom(
        RoomModel(
          id: room.id,
          loungeId: room.loungeId,
          nameAr: room.nameAr,
          nameEn: room.nameEn,
          activityNames: room.activityNames,
          activityIds: room.activityIds,
          spaceType: room.spaceType,
          spaceTypeId: room.spaceTypeId ?? '',
          hourlyRateSingle: room.hourlyRateSingle,
          hourlyRateMulti: room.hourlyRateMulti,
          extraControllerPrice: room.extraControllerPrice,
          isAvailable: room.isAvailable,
          status: room.status,
          maxCapacity: room.maxCapacity,
          featuresAr: room.featuresAr,
          featuresEn: room.featuresEn,
          images: room.images,
          controllersCount: room.controllersCount,
          screenSize: room.screenSize,
          resourceType: room.resourceType,
          requiresScreen: room.requiresScreen,
          requiresControllers: room.requiresControllers,
          pricingModel: room.pricingModel,
          openTimeEnabled: room.openTimeEnabled,
          openTimePricingMode: room.openTimePricingMode,
          openTimeCustomHourlyRate: room.openTimeCustomHourlyRate,
          openTimePriceMultiplier: room.openTimePriceMultiplier,
          openTimeMinimumMinutes: room.openTimeMinimumMinutes,
          openTimeRoundingMinutes: room.openTimeRoundingMinutes,
          openTimeMaxMinutes: room.openTimeMaxMinutes,
          openTimeBufferBeforeBookingMinutes:
              room.openTimeBufferBeforeBookingMinutes,
        ),
      );
      await _localCacheService.remove('cache_rooms_${room.loungeId}');
      return const Right(null);
    } on Object catch (e, stack) {
      AppLogger.error(
        'RoomRepositoryImpl.addRoom failed (loungeId=${room.loungeId})',
        e,
        stack,
      );
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateRoom(RoomEntity room) async {
    try {
      await _remoteSource.updateRoom(
        RoomModel(
          id: room.id,
          loungeId: room.loungeId,
          nameAr: room.nameAr,
          nameEn: room.nameEn,
          activityNames: room.activityNames,
          activityIds: room.activityIds,
          spaceType: room.spaceType,
          spaceTypeId: room.spaceTypeId ?? '',
          hourlyRateSingle: room.hourlyRateSingle,
          hourlyRateMulti: room.hourlyRateMulti,
          extraControllerPrice: room.extraControllerPrice,
          isAvailable: room.isAvailable,
          status: room.status,
          maxCapacity: room.maxCapacity,
          featuresAr: room.featuresAr,
          featuresEn: room.featuresEn,
          images: room.images,
          controllersCount: room.controllersCount,
          screenSize: room.screenSize,
          resourceType: room.resourceType,
          requiresScreen: room.requiresScreen,
          requiresControllers: room.requiresControllers,
          pricingModel: room.pricingModel,
          openTimeEnabled: room.openTimeEnabled,
          openTimePricingMode: room.openTimePricingMode,
          openTimeCustomHourlyRate: room.openTimeCustomHourlyRate,
          openTimePriceMultiplier: room.openTimePriceMultiplier,
          openTimeMinimumMinutes: room.openTimeMinimumMinutes,
          openTimeRoundingMinutes: room.openTimeRoundingMinutes,
          openTimeMaxMinutes: room.openTimeMaxMinutes,
          openTimeBufferBeforeBookingMinutes:
              room.openTimeBufferBeforeBookingMinutes,
        ),
      );
      await _localCacheService.remove('cache_rooms_${room.loungeId}');
      return const Right(null);
    } on Object catch (e, stack) {
      AppLogger.error(
        'RoomRepositoryImpl.updateRoom failed (roomId=${room.id})',
        e,
        stack,
      );
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteRoom(String roomId) async {
    try {
      await _remoteSource.deleteRoom(roomId);
      return const Right(null);
    } on Object catch (e, stack) {
      AppLogger.error(
        'RoomRepositoryImpl.deleteRoom failed (roomId=$roomId)',
        e,
        stack,
      );
      return Left(ServerFailure(e.toString()));
    }
  }
}
