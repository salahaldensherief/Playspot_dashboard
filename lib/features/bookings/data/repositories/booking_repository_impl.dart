import 'package:dartz/dartz.dart';
import 'package:play_spot_dashboard/core/error/failures.dart';
import 'package:play_spot_dashboard/core/utils/paginated_result.dart';
import 'package:play_spot_dashboard/features/bookings/data/datasources/booking_realtime_datasource.dart';
import 'package:play_spot_dashboard/features/bookings/data/datasources/booking_remote_data_source.dart';
import 'package:play_spot_dashboard/features/bookings/data/models/booking_model.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/customer_cancellation_summary.dart';
import 'package:play_spot_dashboard/features/bookings/domain/repositories/booking_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource remoteDataSource;
  final BookingRealtimeDataSource realtimeDataSource;

  BookingRepositoryImpl(this.remoteDataSource, this.realtimeDataSource);

  @override
  Future<Either<Failure, List<Booking>>> getBookings({
    String? loungeId,
    String? status,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final bookings = await remoteDataSource.getBookings(
        loungeId: loungeId,
        status: status,
        limit: limit,
        offset: offset,
      );
      return Right(bookings);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PaginatedResult<Booking>>> getLoungeBookingsPage({
    required String loungeId,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final result = await remoteDataSource.getLoungeBookingsPage(
        loungeId: loungeId,
        page: page,
        pageSize: pageSize,
      );
      return Right(
        PaginatedResult<Booking>(
          items: result.items,
          totalCount: result.totalCount,
          page: result.page,
          pageSize: result.pageSize,
        ),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CustomerCancellationSummary>>
  getBookingCancellationSummary({
    required String loungeId,
    required String userId,
  }) async {
    try {
      final summary = await remoteDataSource.getBookingCancellationSummary(
        loungeId: loungeId,
        userId: userId,
      );
      return Right(summary);
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Stream<List<Booking>> watchBookings({String? loungeId}) {
    return realtimeDataSource.watchBookings(loungeId: loungeId);
  }

  @override
  Future<Either<Failure, void>> updateBookingStatus(
    String id,
    BookingStatus status,
  ) async {
    try {
      await remoteDataSource.updateBookingStatus(id, status.toDbString());
      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.message)));
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Future<Either<Failure, void>> approveBooking(String id) async {
    try {
      await remoteDataSource.approveBooking(id);
      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.message)));
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Future<Either<Failure, void>> confirmCashPayment(
    String bookingId, {
    String? shiftId,
    double? amount,
    double? discountAmount,
    double? discountPercentage,
    String? discountReason,
  }) async {
    try {
      await remoteDataSource.confirmCashPayment(
        bookingId,
        shiftId: shiftId,
        amount: amount,
        discountAmount: discountAmount,
        discountPercentage: discountPercentage,
        discountReason: discountReason,
      );
      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.message)));
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Future<Either<Failure, void>> createBooking(Booking booking) async {
    try {
      final model = BookingModel(
        id: booking.id,
        userId: booking.userId,
        userName: booking.userName,
        userEmail: booking.userEmail,
        userPhone: booking.userPhone,
        loungeId: booking.loungeId,
        roomId: booking.roomId,
        loungeName: booking.loungeName,
        loungeLocation: booking.loungeLocation,
        roomName: booking.roomName,
        controllersCount: booking.controllersCount,
        screenSize: booking.screenSize,
        date: booking.date,
        startTime: booking.startTime,
        endTime: booking.endTime,
        durationMinutes: booking.durationMinutes,
        status: booking.status,
        paymentStatus: booking.paymentStatus,
        totalPrice: booking.totalPrice,
        addonsPrice: booking.addonsPrice,
        voucherDiscount: booking.voucherDiscount,
        voucherCode: booking.voucherCode,
        discountAmount: booking.discountAmount,
        discountPercentage: booking.discountPercentage,
        discountReason: booking.discountReason,
        extras: booking.extras,
        lat: booking.lat,
        lng: booking.lng,
        shiftId: booking.shiftId,
        playMode: booking.playMode,
        roomPrice: booking.roomPrice,
        paymentMethod: booking.paymentMethod,
        senderWalletPhone: booking.senderWalletPhone,
      );
      await remoteDataSource.createBooking(model);
      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.message)));
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> validateVoucherByCode(
    String voucherCode,
  ) async {
    try {
      final res = await remoteDataSource.validateVoucherByCode(voucherCode);
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Future<Either<Failure, void>> consumeVoucherByCode(
    String voucherCode,
    String bookingId,
  ) async {
    try {
      await remoteDataSource.consumeVoucherByCode(voucherCode, bookingId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> calculateBookingTotal({
    required String roomId,
    required double durationHours,
    String? voucherCode,
    double manualDiscount = 0.0,
    String? manualDiscountReason,
  }) async {
    try {
      final res = await remoteDataSource.calculateBookingTotal(
        roomId: roomId,
        durationHours: durationHours,
        voucherCode: voucherCode,
        manualDiscount: manualDiscount,
        manualDiscountReason: manualDiscountReason,
      );
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> verifyAndHoldSlot({
    required String roomId,
    required DateTime startTime,
    required DateTime endTime,
    String? userId,
    int holdMinutes = 10,
  }) async {
    try {
      final res = await remoteDataSource.verifyAndHoldSlot(
        roomId: roomId,
        startTime: startTime,
        endTime: endTime,
        userId: userId,
        holdMinutes: holdMinutes,
      );
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Future<Either<Failure, void>> swapRoom(
    String bookingId,
    String newRoomId,
    String actionBy,
  ) async {
    try {
      await remoteDataSource.swapRoom(bookingId, newRoomId, actionBy);
      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.message)));
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Future<Either<Failure, void>> startBookingSession(String bookingId) async {
    try {
      await remoteDataSource.startBookingSession(bookingId);
      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.message)));
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Future<Either<Failure, void>> extendBookingSession(
    String bookingId,
    int additionalMinutes,
  ) async {
    try {
      await remoteDataSource.extendBookingSession(bookingId, additionalMinutes);
      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(
        ServerFailure(
          e.message.contains('BOOKING_EXTENSION_CONFLICT')
              ? 'booking_extension_conflict'
              : 'booking_extension_failed',
        ),
      );
    } catch (_) {
      return const Left(ServerFailure('booking_extension_failed'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> startOpenTimeSession({
    required String roomId,
    String? customerName,
    String? customerPhone,
    String playMode = 'single',
    String? activityId,
    int? rateRevision,
  }) async {
    try {
      final result = await remoteDataSource.startOpenTimeSession(
        roomId: roomId,
        customerName: customerName,
        customerPhone: customerPhone,
        playMode: playMode,
        activityId: activityId,
        rateRevision: rateRevision,
      );
      return Right(result);
    } on PostgrestException catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.message)));
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> completeOpenTimeSession(
    String bookingId,
  ) async {
    try {
      final result = await remoteDataSource.completeOpenTimeSession(bookingId);
      return Right(result);
    } on PostgrestException catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.message)));
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Future<Either<Failure, void>> autoCancelExpiredBookings() async {
    try {
      await remoteDataSource.autoCancelExpiredBookings();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Future<Either<Failure, void>> approveManualBooking(
    String bookingId,
    String actionBy,
  ) async {
    try {
      await remoteDataSource.approveManualBooking(bookingId, actionBy);
      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.message)));
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Future<Either<Failure, void>> verifyNoDepositTransfer({
    required String bookingId,
    required String shiftId,
    required String evidenceReference,
    required int expectedAmountMinor,
  }) async {
    try {
      await remoteDataSource.verifyNoDepositTransfer(
        bookingId: bookingId,
        shiftId: shiftId,
        evidenceReference: evidenceReference,
        expectedAmountMinor: expectedAmountMinor,
      );
      return const Right(null);
    } catch (_) {
      return const Left(ServerFailure('transfer_settlement_unconfirmed'));
    }
  }

  @override
  Future<Either<Failure, void>> verifyManualDeposit({
    required String bookingId,
    required String shiftId,
    required String evidenceReference,
    required String fundsHolder,
  }) async {
    try {
      await remoteDataSource.verifyManualDeposit(
        bookingId: bookingId,
        shiftId: shiftId,
        evidenceReference: evidenceReference,
        fundsHolder: fundsHolder,
      );
      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.message)));
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  @override
  Future<Either<Failure, void>> rejectManualBooking(
    String bookingId,
    String reason,
    String actionBy,
  ) async {
    try {
      await remoteDataSource.rejectManualBooking(bookingId, reason, actionBy);
      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.message)));
    } catch (e) {
      return Left(ServerFailure(_mapBookingErrorMessage(e.toString())));
    }
  }

  String _mapBookingErrorMessage(String message) {
    final clean = message.toLowerCase();
    if (clean.contains('checkout_price_changed')) {
      return 'activity_price_changed';
    }
    if (clean.contains('no_open_shift')) return 'booking_requires_open_shift';
    if (clean.contains('payment_required_before_session_start')) {
      return 'booking_payment_required_before_start';
    }
    if (clean.contains('booking_not_startable') ||
        clean.contains('not startable from current status')) {
      return 'booking_not_startable';
    }
    if (clean.contains('room_has_active_session')) {
      return 'room_has_active_session';
    }
    if (clean.contains('room_not_available_for_session')) {
      return 'room_not_available_for_session';
    }
    if (clean.contains('cash payment is disabled') ||
        clean.contains('cash is disabled')) {
      return 'booking_cash_unavailable';
    }
    if (clean.contains('first booking must use') ||
        clean.contains('first_booking') ||
        clean.contains('first booking')) {
      return 'booking_first_visit_requires_prepayment';
    }
    if (clean.contains('sender_wallet_phone is required') ||
        clean.contains('sender_wallet_phone')) {
      return 'booking_sender_wallet_required';
    }
    if (clean.contains('23p01') ||
        clean.contains('bookings_room_booking_period_excl') ||
        clean.contains('exclusion')) {
      return 'booking_time_unavailable';
    }
    if (clean.contains('open_time_disabled')) {
      return 'booking_open_time_disabled';
    }
    if (clean.contains('next_booking_too_soon')) {
      return 'booking_next_booking_too_soon';
    }
    if (clean.contains('open_time_max_exceeded')) {
      return 'booking_open_time_limit_exceeded';
    }
    return message.replaceFirst('Exception: ', '');
  }
}
