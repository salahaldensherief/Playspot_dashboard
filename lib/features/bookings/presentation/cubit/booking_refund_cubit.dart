import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/repositories/booking_refund_repository.dart';

class BookingRefundState {
  final BookingRefundSummary? summary;
  final RefundReceipt? receipt;
  final RefundFailureKind? error;
  final bool busy, fresh;
  const BookingRefundState({
    this.summary,
    this.receipt,
    this.error,
    this.busy = false,
    this.fresh = false,
  });
}

class BookingRefundCubit extends Cubit<BookingRefundState> {
  final BookingRefundRepository repository;
  final String bookingId, loungeId;
  final bool Function()? canAccess;
  BookingRefundCubit(
    this.repository,
    this.bookingId,
    this.loungeId, {
    this.canAccess,
  }) : super(const BookingRefundState());

  Future<void> load() async {
    if (canAccess?.call() == false) {
      emit(const BookingRefundState(error: RefundFailureKind.denied));
      return;
    }
    if (state.busy) return;
    emit(
      BookingRefundState(
        summary: state.summary,
        receipt: state.receipt,
        busy: true,
      ),
    );
    await _refresh(state.receipt);
  }

  Future<void> _refresh(RefundReceipt? receipt) async {
    if (canAccess?.call() == false) {
      if (!isClosed) {
        emit(const BookingRefundState(error: RefundFailureKind.denied));
      }
      return;
    }
    try {
      final summary = await repository.summary(bookingId, loungeId);
      if (!isClosed && canAccess?.call() == false) {
        emit(const BookingRefundState(error: RefundFailureKind.denied));
        return;
      }
      if (!isClosed) {
        emit(
          BookingRefundState(summary: summary, receipt: receipt, fresh: true),
        );
      }
    } on Object catch (e, stack) {
      AppLogger.error(
        'BookingRefundCubit._refresh failed (bookingId=$bookingId, loungeId=$loungeId)',
        e,
        stack,
      );
      if (!isClosed) {
        if (canAccess?.call() == false) {
          emit(const BookingRefundState(error: RefundFailureKind.denied));
          return;
        }
        emit(
          BookingRefundState(
            summary: state.summary,
            receipt: receipt,
            error: e is RefundFailure ? e.kind : RefundFailureKind.unavailable,
          ),
        );
      }
    }
  }

  Future<void> _write(
    Future<RefundReceipt> Function(BookingRefundSummary) action, {
    String? shiftId,
  }) async {
    if (state.busy ||
        canAccess?.call() == false ||
        !state.fresh ||
        state.summary == null ||
        !repository.writesEnabled) {
      return;
    }
    final summary = state.summary!;
    emit(BookingRefundState(summary: summary, busy: true));
    try {
      final receipt = await action(summary);
      if (!isClosed) await _refresh(receipt);
    } on Object catch (e, stack) {
      AppLogger.error(
        'BookingRefundCubit._write failed (bookingId=$bookingId, shiftId=$shiftId)',
        e,
        stack,
      );
      if (!isClosed) {
        emit(
          BookingRefundState(
            summary: summary,
            error: e is RefundFailure ? e.kind : RefundFailureKind.uncertain,
          ),
        );
      }
    }
  }

  Future<void> initiate(
    String collectionId,
    int amount,
    String reason,
    bool policyOverride,
  ) => _write(
    (s) => repository.initiate(
      summary: s,
      collectionId: collectionId,
      amountMinor: amount,
      reason: reason,
      policyOverride: policyOverride,
    ),
  );
  Future<void> execute(
    BookingRefundRequest request,
    String shift,
    String evidence,
  ) => _write(
    (s) => repository.execute(
      summary: s,
      request: request,
      shiftId: shift,
      evidence: evidence,
    ),
    shiftId: shift,
  );
}
