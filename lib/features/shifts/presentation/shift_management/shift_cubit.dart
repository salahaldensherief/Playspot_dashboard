import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/shift_entity.dart';
import '../../domain/entities/shift_expense_entity.dart';
import '../../domain/repositories/shift_repository.dart';
import '../../domain/use_cases/close_shift_use_case.dart';
import '../../domain/use_cases/get_active_shift_use_case.dart';
import '../../domain/use_cases/get_lounge_live_shift_overview_use_case.dart';
import '../../domain/use_cases/open_shift_use_case.dart';
import 'shift_details_fetcher.dart';
import 'shift_realtime_subscription_manager.dart';
import 'shift_state.dart';

class ShiftCubit extends Cubit<ShiftState> {
  final GetActiveShiftUseCase getActiveShiftUseCase;
  final GetLoungeLiveShiftOverviewUseCase getLoungeLiveShiftOverviewUseCase;
  final OpenShiftUseCase openShiftUseCase;
  final CloseShiftUseCase closeShiftUseCase;
  final ShiftRepository repository;
  final ShiftRealtimeSubscriptionManager _realtimeManager;
  final ShiftDetailsFetcher _detailsFetcher;
  int _scopeGeneration = 0;
  int _shiftGeneration = 0;
  int _overviewGeneration = 0;
  int _historyGeneration = 0;
  String? _loungeScope;

  ShiftCubit({
    required this.getActiveShiftUseCase,
    required this.getLoungeLiveShiftOverviewUseCase,
    required this.openShiftUseCase,
    required this.closeShiftUseCase,
    required this.repository,
    SupabaseClient? supabaseClient,
  }) : _realtimeManager = ShiftRealtimeSubscriptionManager(supabaseClient),
       _detailsFetcher = ShiftDetailsFetcher(repository),
       super(ShiftState.initial());

  void setupRealtimeSubscription(String loungeId) {
    _realtimeManager.subscribe(
      loungeId: loungeId,
      onShiftChanged: () => checkActiveShift(loungeId),
      onOverviewChanged: () => getLiveShiftOverview(loungeId),
    );
  }

  @override
  Future<void> close() {
    _realtimeManager.unsubscribe();
    return super.close();
  }

  Future<void> getLiveShiftOverview(String loungeId) async {
    if (loungeId.isEmpty) {
      emit(state.copyWith(status: ShiftStatus.initial));
      return;
    }
    if (isClosed) return;
    final scope = _loungeScope;
    if (scope != null && scope != loungeId) return;
    final generation = ++_overviewGeneration;

    final result = await getLoungeLiveShiftOverviewUseCase(loungeId);
    if (isClosed ||
        generation != _overviewGeneration ||
        (_loungeScope != null && _loungeScope != loungeId)) {
      return;
    }

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ShiftStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (overview) => emit(
        state.copyWith(
          status: overview.hasActiveShift
              ? ShiftStatus.active
              : ShiftStatus.initial,
          liveOverview: overview,
          clearActiveShift: !overview.hasActiveShift,
        ),
      ),
    );
  }

  Future<void> checkActiveShift(String loungeId) async {
    if (isClosed) return;
    final generation = ++_shiftGeneration;
    ++_overviewGeneration;
    if (_loungeScope != loungeId) {
      ++_scopeGeneration;
      ++_historyGeneration;
      _loungeScope = loungeId;
      emit(const ShiftState(status: ShiftStatus.loading));
    }
    if (loungeId.isEmpty) {
      emit(
        state.copyWith(
          status: ShiftStatus.initial,
          activeShift: null,
          clearActiveShift: true,
        ),
      );
      return;
    }
    if (isClosed) return;
    emit(state.copyWith(status: ShiftStatus.loading));

    try {
      final result = await getActiveShiftUseCase(loungeId);
      if (isClosed || generation != _shiftGeneration) return;

      result.fold(
        (failure) => emit(
          state.copyWith(
            status: ShiftStatus.error,
            errorMessage: failure.message,
          ),
        ),
        (shift) {
          emit(
            state.copyWith(
              status: shift != null ? ShiftStatus.active : ShiftStatus.initial,
              activeShift: shift,
              clearActiveShift: shift == null,
            ),
          );
          getLiveShiftOverview(loungeId);
        },
      );
    } catch (e) {
      if (isClosed || generation != _shiftGeneration) return;
      emit(
        state.copyWith(status: ShiftStatus.error, errorMessage: e.toString()),
      );
    }
  }

  Future<bool> _verifyAndSyncShift(String loungeId, int scopeGeneration) async {
    final verifyResult = await getActiveShiftUseCase(loungeId);
    if (isClosed || scopeGeneration != _scopeGeneration) return false;

    return verifyResult.fold(
      (failure) {
        emit(
          state.copyWith(
            status: ShiftStatus.error,
            errorMessage: failure.message,
          ),
        );
        return false;
      },
      (shift) {
        if (shift != null) {
          debugPrint('🟢 [ShiftCubit] Shift verified & active.');
          emit(state.copyWith(status: ShiftStatus.active, activeShift: shift));
          getLiveShiftOverview(loungeId);
          return true;
        } else {
          debugPrint('🔴 [ShiftCubit] Shift created but verify returned null.');
          emit(
            state.copyWith(
              status: ShiftStatus.error,
              errorMessage: 'Shift created but failed to sync from database.',
            ),
          );
          return false;
        }
      },
    );
  }

  Future<void> openShift(String loungeId, double startingCash) async {
    if (isClosed) return;
    if (loungeId.isEmpty || loungeId == 'null') {
      emit(
        state.copyWith(
          status: ShiftStatus.error,
          errorMessage:
              'Cannot open shift: No Lounge ID assigned to this account.',
        ),
      );
      return;
    }

    final scopeGeneration = _scopeGeneration;
    emit(state.copyWith(status: ShiftStatus.loading));
    try {
      final openResult = await openShiftUseCase(loungeId, startingCash);
      if (isClosed || scopeGeneration != _scopeGeneration) return;

      await openResult.fold((failure) async {
        if (failure.message.contains('مفتوح') ||
            failure.message.contains('already') ||
            failure.message.contains('إغلاق')) {
          await checkActiveShift(loungeId);
          if (isClosed || scopeGeneration != _scopeGeneration) return;
          if (state.activeShift != null) {
            return;
          }
        }
        emit(
          state.copyWith(
            status: ShiftStatus.error,
            errorMessage: failure.message,
          ),
        );
      }, (_) => _verifyAndSyncShift(loungeId, scopeGeneration));
    } catch (e) {
      if (isClosed || scopeGeneration != _scopeGeneration) return;
      if (e.toString().contains('مفتوح') ||
          e.toString().contains('already') ||
          e.toString().contains('إغلاق')) {
        await checkActiveShift(loungeId);
        if (state.activeShift != null) {
          return;
        }
      }
      emit(
        state.copyWith(status: ShiftStatus.error, errorMessage: e.toString()),
      );
    }
  }

  Future<bool> quickOpenShift(
    String loungeId, [
    double startingCash = 0.0,
  ]) async {
    if (isClosed) return false;
    if (loungeId.isEmpty || loungeId == 'null') {
      emit(
        state.copyWith(
          status: ShiftStatus.error,
          errorMessage: 'Cannot open shift: No Lounge ID assigned.',
        ),
      );
      return false;
    }

    final scopeGeneration = _scopeGeneration;
    emit(state.copyWith(status: ShiftStatus.loading));
    try {
      final openResult = await repository.quickOpenShift(
        loungeId,
        startingCash,
      );
      if (isClosed || scopeGeneration != _scopeGeneration) return false;

      return await openResult.fold((failure) async {
        if (failure.message.contains('مفتوح') ||
            failure.message.contains('already') ||
            failure.message.contains('إغلاق')) {
          await checkActiveShift(loungeId);
          if (isClosed || scopeGeneration != _scopeGeneration) return false;
          if (state.activeShift != null) {
            return true;
          }
        }
        emit(
          state.copyWith(
            status: ShiftStatus.error,
            errorMessage: failure.message,
          ),
        );
        return false;
      }, (_) => _verifyAndSyncShift(loungeId, scopeGeneration));
    } catch (e) {
      if (isClosed || scopeGeneration != _scopeGeneration) return false;
      if (e.toString().contains('مفتوح') ||
          e.toString().contains('already') ||
          e.toString().contains('إغلاق')) {
        await checkActiveShift(loungeId);
        if (state.activeShift != null) {
          return true;
        }
      }
      emit(
        state.copyWith(status: ShiftStatus.error, errorMessage: e.toString()),
      );
      return false;
    }
  }

  Future<void> closeShift(
    String shiftId,
    double actualCash,
    String? notes,
    String loungeId,
  ) async {
    if (isClosed) return;
    final scopeGeneration = _scopeGeneration;
    emit(state.copyWith(status: ShiftStatus.loading));

    try {
      final result = await closeShiftUseCase(
        shiftId,
        actualCash,
        notes,
        loungeId: loungeId,
      );
      if (isClosed || scopeGeneration != _scopeGeneration) return;

      result.fold(
        (failure) => emit(
          state.copyWith(
            status: ShiftStatus.error,
            errorMessage: failure.message,
          ),
        ),
        (closedShift) {
          emit(
            state.copyWith(
              status: ShiftStatus.closed,
              lastClosedShift: closedShift,
              activeShift: null,
            ),
          );
          getLiveShiftOverview(loungeId);
        },
      );
    } catch (e) {
      if (isClosed || scopeGeneration != _scopeGeneration) return;
      emit(
        state.copyWith(status: ShiftStatus.error, errorMessage: e.toString()),
      );
    }
  }

  Future<void> fetchShiftHistory({String? loungeId}) async {
    if (isClosed) return;
    final generation = ++_historyGeneration;
    emit(state.copyWith(status: ShiftStatus.loading, shifts: const []));
    final result = await repository.getShiftHistory(loungeId: loungeId);

    if (isClosed || generation != _historyGeneration) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ShiftStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (shifts) => emit(
        state.copyWith(
          status: ShiftStatus.active,
          shifts: shifts
              .where((s) => loungeId == null || s.loungeId == loungeId)
              .toList(),
        ),
      ),
    );
  }

  Future<void> fetchShiftReport({
    String? loungeId,
    DateTime? startDate,
    DateTime? endDate,
    String? cashierId,
  }) async {
    if (isClosed) return;
    final generation = ++_historyGeneration;
    emit(state.copyWith(status: ShiftStatus.loading, shifts: const []));
    final result = await repository.getShiftReport(
      loungeId: loungeId,
      startDate: startDate,
      endDate: endDate,
      cashierId: cashierId,
    );

    if (isClosed || generation != _historyGeneration) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ShiftStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (shifts) => emit(
        state.copyWith(
          status: ShiftStatus.active,
          shifts: shifts
              .where((s) => loungeId == null || s.loungeId == loungeId)
              .toList(),
        ),
      ),
    );
  }

  Future<void> getCashierPerformance({
    String? loungeId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (isClosed) return;
    final result = await repository.getCashierPerformance(
      loungeId: loungeId,
      startDate: startDate,
      endDate: endDate,
    );

    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ShiftStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (list) => emit(
        state.copyWith(
          status: ShiftStatus.active,
          clearErrorMessage: true,
          cashierPerformances: list,
        ),
      ),
    );
  }

  Future<void> getLoungeComparison({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (isClosed) return;
    final result = await repository.getLoungeComparison(
      startDate: startDate,
      endDate: endDate,
    );

    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ShiftStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (list) => emit(
        state.copyWith(
          status: ShiftStatus.active,
          clearErrorMessage: true,
          loungeComparisons: list,
        ),
      ),
    );
  }

  Future<void> fetchShiftDetails(ShiftEntity shift) async {
    if (isClosed) return;
    emit(state.copyWith(selectedShiftDetails: shift));

    final updatedState = await _detailsFetcher.fetchDetails(
      shift: shift,
      currentState: state,
    );
    if (!isClosed) emit(updatedState);
  }

  Future<void> fetchShiftExpenses(String shiftId) async {
    if (shiftId.isEmpty || isClosed) return;
    final result = await repository.fetchShiftExpenses(shiftId);
    if (isClosed) return;

    result.fold(
      (failure) => debugPrint(
        '🔴 [ShiftCubit] Fetch Expenses Failed: ${failure.message}',
      ),
      (expenses) => emit(state.copyWith(expenses: expenses)),
    );
  }

  Future<bool> addShiftExpense({
    required String shiftId,
    required String loungeId,
    required double amount,
    required String reason,
    required String type,
  }) async {
    if (isClosed) return false;

    final expense = ShiftExpenseEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      shiftId: shiftId,
      loungeId: loungeId,
      amount: amount,
      type: type,
      reason: reason,
      createdAt: DateTime.now(),
    );

    final result = await repository.addShiftExpense(expense);
    if (isClosed) return false;

    return result.fold(
      (failure) {
        debugPrint('🔴 [ShiftCubit] Add Expense Failed: ${failure.message}');
        emit(
          state.copyWith(
            status: ShiftStatus.error,
            errorMessage: failure.message,
          ),
        );
        return false;
      },
      (_) async {
        debugPrint('🟢 [ShiftCubit] Add Expense Succeeded');
        await fetchShiftExpenses(shiftId);
        getLiveShiftOverview(loungeId);
        return true;
      },
    );
  }

  Future<void> approveShift(
    String shiftId,
    String managerId,
    String? notes, {
    String? loungeId,
  }) async {
    if (isClosed) return;
    final scopeGeneration = _scopeGeneration;
    emit(state.copyWith(status: ShiftStatus.loading));

    final result = await repository.approveShift(shiftId, managerId, notes);
    if (isClosed || scopeGeneration != _scopeGeneration) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ShiftStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (_) {
        fetchShiftHistory(loungeId: loungeId);
        if (loungeId != null) getLiveShiftOverview(loungeId);
      },
    );
  }

  void resetToInitial() {
    ++_historyGeneration;
    ++_scopeGeneration;
    ++_shiftGeneration;
    ++_overviewGeneration;
    _loungeScope = null;
    if (!isClosed) emit(ShiftState.initial());
  }
}
