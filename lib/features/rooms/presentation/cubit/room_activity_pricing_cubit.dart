import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/room_activity_pricing.dart';
import '../../domain/repositories/room_repository.dart';

class RoomActivityPricingState extends Equatable {
  final RoomActivityPricing? pricing;
  final bool busy;
  final String? error;
  final bool saved;
  const RoomActivityPricingState({
    this.pricing,
    this.busy = false,
    this.error,
    this.saved = false,
  });
  @override
  List<Object?> get props => [pricing, busy, error, saved];
}

class RoomActivityPricingCubit extends Cubit<RoomActivityPricingState> {
  final RoomRepository repository;
  final String roomId;
  final bool Function()? canAccess;
  RoomActivityPricingCubit(this.repository, this.roomId, {this.canAccess})
    : super(const RoomActivityPricingState());
  Future<void> load() async {
    if (state.busy || canAccess?.call() == false) return;
    emit(const RoomActivityPricingState(busy: true));
    final result = await repository.getActivityPricing(roomId);
    if (isClosed || canAccess?.call() == false) return;
    result.fold(
      (f) => emit(RoomActivityPricingState(error: f.message)),
      (p) => emit(RoomActivityPricingState(pricing: p)),
    );
  }

  Future<void> save(String mode, List<RoomActivityRate> entries) async {
    if (state.busy ||
        state.pricing?.canConfigure != true ||
        canAccess?.call() == false) {
      return;
    }
    emit(RoomActivityPricingState(pricing: state.pricing, busy: true));
    final result = await repository.configureActivityPricing(
      roomId,
      mode,
      entries,
    );
    if (isClosed || canAccess?.call() == false) return;
    // On an uncertain response the user must reload the canonical configuration.
    result.fold(
      (f) => emit(RoomActivityPricingState(error: f.message)),
      (p) => emit(RoomActivityPricingState(pricing: p, saved: true)),
    );
  }
}
