import '../services/session_clock.dart';
import 'package:equatable/equatable.dart';
import 'booking_status.dart';
import 'payment_enums.dart';
import '../services/booking_schedule.dart';

export 'booking_status.dart';
export 'payment_enums.dart';

class Booking extends Equatable {
  final String id;
  final String userId;
  final String? userName;
  final String? userEmail;
  final String? userPhone;
  final String loungeId;
  final String roomId;
  final String loungeName;
  final String loungeLocation;
  final String roomName;
  final int controllersCount;
  final String screenSize;
  final DateTime date;
  final String startTime;
  final String endTime;
  final DateTime? scheduledStartUtc;
  final DateTime? scheduledEndUtc;
  final int durationMinutes;
  final BookingStatus status;
  final PaymentStatus paymentStatus;
  final double totalPrice;
  final double? addonsPrice;
  final double? voucherDiscount;
  final String? voucherCode;
  final double? discountAmount;
  final double? discountPercentage;
  final String? discountReason;
  final List<Map<String, dynamic>> extras;
  final List<Map<String, dynamic>> canteenOrders;
  final double? lat;
  final double? lng;
  final String? shiftId;
  final String? playMode;
  final double? roomPrice;
  final int? visitNumber;
  final String? paymentMethod;
  final String? receiptUrl;
  final DateTime? expiresAt;
  final bool isFirstBooking;
  final String? senderWalletPhone;
  final String? transactionReference;
  final DateTime? checkedInAt;
  final DateTime? createdAt;
  final String? cancellationReason;
  final String? rejectionReason;
  final String? cancelledBy;
  final DateTime? cancelledAt;
  final bool hasSessionTiming;
  final Duration serverClockOffset;
  final bool isOpenTime;
  final DateTime? openTimeStartedAt;
  final DateTime? openTimeEndedAt;
  final Map<String, dynamic> openTimePricingSnapshot;
  final bool? depositRequired;
  final bool depositPaid;
  final double? depositAmount;
  final String? confirmationStatus;
  final String? selectedActivityId;
  final String? selectedActivityName;
  final double? agreedActivityHourlyRate;
  final bool paymentAfterPlay;
  final bool financialAmountsConfirmed;
  final int? netCollectedMinor;
  final int? grossCollectedMinor;
  final int? totalRefundedMinor;
  final int? balanceDueMinor;

  const Booking({
    required this.id,
    required this.userId,
    this.userName,
    this.userEmail,
    this.userPhone,
    required this.loungeId,
    required this.roomId,
    this.loungeName = '',
    this.loungeLocation = '',
    this.roomName = '',
    this.controllersCount = 0,
    this.screenSize = '',
    required this.date,
    required this.startTime,
    required this.endTime,
    this.scheduledStartUtc,
    this.scheduledEndUtc,
    this.durationMinutes = 60,
    required this.status,
    this.paymentStatus = PaymentStatus.unpaid,
    required this.totalPrice,
    this.addonsPrice,
    this.voucherDiscount,
    this.voucherCode,
    this.discountAmount,
    this.discountPercentage,
    this.discountReason,
    this.extras = const [],
    this.canteenOrders = const [],
    this.lat,
    this.lng,
    this.shiftId,
    this.playMode,
    this.roomPrice,
    this.visitNumber,
    this.paymentMethod,
    this.receiptUrl,
    this.expiresAt,
    this.isFirstBooking = false,
    this.senderWalletPhone,
    this.transactionReference,
    this.checkedInAt,
    this.createdAt,
    this.cancellationReason,
    this.rejectionReason,
    this.cancelledBy,
    this.cancelledAt,
    this.hasSessionTiming = true,
    this.serverClockOffset = Duration.zero,
    this.isOpenTime = false,
    this.openTimeStartedAt,
    this.openTimeEndedAt,
    this.openTimePricingSnapshot = const {},
    this.depositRequired,
    this.depositPaid = false,
    this.depositAmount,
    this.confirmationStatus,
    this.selectedActivityId,
    this.selectedActivityName,
    this.agreedActivityHourlyRate,
    this.paymentAfterPlay = false,
    this.financialAmountsConfirmed = false,
    this.netCollectedMinor,
    this.grossCollectedMinor,
    this.totalRefundedMinor,
    this.balanceDueMinor,
  });

  bool get isOpenEnded => isOpenTime || durationMinutes <= 0;

  double? get confirmedCollectedAmount =>
      (financialAmountsConfirmed && netCollectedMinor != null)
      ? netCollectedMinor! / 100.0
      : null;

  double? get confirmedBalanceDueAmount =>
      (financialAmountsConfirmed && balanceDueMinor != null)
      ? balanceDueMinor! / 100.0
      : null;

  double? get confirmedRefundedAmount =>
      (financialAmountsConfirmed &&
          totalRefundedMinor != null &&
          totalRefundedMinor! > 0)
      ? totalRefundedMinor! / 100.0
      : null;

  bool get needsPaymentProofReview =>
      status == BookingStatus.pendingVerification ||
      (receiptUrl?.trim().isNotEmpty == true &&
          paymentStatus != PaymentStatus.paid);

  /// Helper to determine if booking was cancelled by the client after approval
  bool get isCancelledByClient =>
      status == BookingStatus.cancelled &&
      cancelledBy != null &&
      cancelledBy!.trim().isNotEmpty &&
      cancelledBy!.trim() == userId.trim();

  @override
  List<Object?> get props => [
    id,
    userId,
    userName,
    userEmail,
    userPhone,
    loungeId,
    roomId,
    loungeName,
    loungeLocation,
    roomName,
    controllersCount,
    screenSize,
    date,
    startTime,
    endTime,
    scheduledStartUtc,
    scheduledEndUtc,
    durationMinutes,
    status,
    paymentStatus,
    totalPrice,
    addonsPrice,
    voucherDiscount,
    voucherCode,
    discountAmount,
    discountPercentage,
    discountReason,
    extras,
    canteenOrders,
    lat,
    lng,
    shiftId,
    playMode,
    roomPrice,
    visitNumber,
    paymentMethod,
    receiptUrl,
    expiresAt,
    isFirstBooking,
    senderWalletPhone,
    transactionReference,
    checkedInAt,
    createdAt,
    cancellationReason,
    cancelledBy,
    cancelledAt,
    isOpenTime,
    openTimeStartedAt,
    openTimeEndedAt,
    openTimePricingSnapshot,
    depositRequired,
    depositPaid,
    depositAmount,
    confirmationStatus,
    selectedActivityId,
    selectedActivityName,
    agreedActivityHourlyRate,
    paymentAfterPlay,
    financialAmountsConfirmed,
    netCollectedMinor,
    grossCollectedMinor,
    totalRefundedMinor,
    balanceDueMinor,
  ];

  Booking copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userEmail,
    String? userPhone,
    String? loungeId,
    String? roomId,
    String? loungeName,
    String? loungeLocation,
    String? roomName,
    int? controllersCount,
    String? screenSize,
    DateTime? date,
    String? startTime,
    String? endTime,
    DateTime? scheduledStartUtc,
    DateTime? scheduledEndUtc,
    int? durationMinutes,
    BookingStatus? status,
    PaymentStatus? paymentStatus,
    double? totalPrice,
    double? addonsPrice,
    double? voucherDiscount,
    String? voucherCode,
    double? discountAmount,
    double? discountPercentage,
    String? discountReason,
    List<Map<String, dynamic>>? extras,
    List<Map<String, dynamic>>? canteenOrders,
    double? lat,
    double? lng,
    String? shiftId,
    String? playMode,
    double? roomPrice,
    int? visitNumber,
    String? paymentMethod,
    String? receiptUrl,
    DateTime? expiresAt,
    bool? isFirstBooking,
    String? senderWalletPhone,
    String? transactionReference,
    DateTime? checkedInAt,
    DateTime? createdAt,
    String? cancellationReason,
    String? rejectionReason,
    String? cancelledBy,
    DateTime? cancelledAt,
    bool? isOpenTime,
    DateTime? openTimeStartedAt,
    DateTime? openTimeEndedAt,
    Map<String, dynamic>? openTimePricingSnapshot,
    bool? depositRequired,
    bool? depositPaid,
    double? depositAmount,
    String? confirmationStatus,
    String? selectedActivityId,
    String? selectedActivityName,
    double? agreedActivityHourlyRate,
    bool? paymentAfterPlay,
    bool? financialAmountsConfirmed,
    int? netCollectedMinor,
    int? grossCollectedMinor,
    int? totalRefundedMinor,
    int? balanceDueMinor,
  }) {
    return Booking(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userPhone: userPhone ?? this.userPhone,
      loungeId: loungeId ?? this.loungeId,
      roomId: roomId ?? this.roomId,
      loungeName: loungeName ?? this.loungeName,
      loungeLocation: loungeLocation ?? this.loungeLocation,
      roomName: roomName ?? this.roomName,
      controllersCount: controllersCount ?? this.controllersCount,
      screenSize: screenSize ?? this.screenSize,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      scheduledStartUtc: scheduledStartUtc ?? this.scheduledStartUtc,
      scheduledEndUtc: scheduledEndUtc ?? this.scheduledEndUtc,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      totalPrice: totalPrice ?? this.totalPrice,
      addonsPrice: addonsPrice ?? this.addonsPrice,
      voucherDiscount: voucherDiscount ?? this.voucherDiscount,
      voucherCode: voucherCode ?? this.voucherCode,
      discountAmount: discountAmount ?? this.discountAmount,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      discountReason: discountReason ?? this.discountReason,
      extras: extras ?? this.extras,
      canteenOrders: canteenOrders ?? this.canteenOrders,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      shiftId: shiftId ?? this.shiftId,
      playMode: playMode ?? this.playMode,
      roomPrice: roomPrice ?? this.roomPrice,
      visitNumber: visitNumber ?? this.visitNumber,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      receiptUrl: receiptUrl ?? this.receiptUrl,
      expiresAt: expiresAt ?? this.expiresAt,
      isFirstBooking: isFirstBooking ?? this.isFirstBooking,
      senderWalletPhone: senderWalletPhone ?? this.senderWalletPhone,
      transactionReference: transactionReference ?? this.transactionReference,
      checkedInAt: checkedInAt ?? this.checkedInAt,
      createdAt: createdAt ?? this.createdAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      cancelledBy: cancelledBy ?? this.cancelledBy,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      hasSessionTiming: hasSessionTiming,
      serverClockOffset: serverClockOffset,
      isOpenTime: isOpenTime ?? this.isOpenTime,
      openTimeStartedAt: openTimeStartedAt ?? this.openTimeStartedAt,
      openTimeEndedAt: openTimeEndedAt ?? this.openTimeEndedAt,
      openTimePricingSnapshot:
          openTimePricingSnapshot ?? this.openTimePricingSnapshot,
      depositRequired: depositRequired ?? this.depositRequired,
      depositPaid: depositPaid ?? this.depositPaid,
      depositAmount: depositAmount ?? this.depositAmount,
      confirmationStatus: confirmationStatus ?? this.confirmationStatus,
      selectedActivityId: selectedActivityId ?? this.selectedActivityId,
      selectedActivityName: selectedActivityName ?? this.selectedActivityName,
      agreedActivityHourlyRate:
          agreedActivityHourlyRate ?? this.agreedActivityHourlyRate,
      paymentAfterPlay: paymentAfterPlay ?? this.paymentAfterPlay,
      financialAmountsConfirmed:
          financialAmountsConfirmed ?? this.financialAmountsConfirmed,
      netCollectedMinor: netCollectedMinor ?? this.netCollectedMinor,
      grossCollectedMinor: grossCollectedMinor ?? this.grossCollectedMinor,
      totalRefundedMinor: totalRefundedMinor ?? this.totalRefundedMinor,
      balanceDueMinor: balanceDueMinor ?? this.balanceDueMinor,
    );
  }

  /// Helper to determine if booking is cash or manual transfer
  bool get isCashPayment {
    final pm = (paymentMethod ?? 'cash').toLowerCase().trim();
    return pm == 'cash' || pm.isEmpty;
  }

  bool get hasVerifiedReservationDeposit =>
      depositRequired == true &&
      depositPaid &&
      (depositAmount ?? 0) > 0 &&
      confirmationStatus == 'confirmed' &&
      paymentStatus == PaymentStatus.partial;

  bool get canVerifyNoDepositTransfer =>
      status == BookingStatus.completed &&
      paymentStatus == PaymentStatus.unpaid &&
      paymentMethod == 'manual_transfer' &&
      selectedActivityId != null &&
      depositRequired == false &&
      paymentAfterPlay;

  /// Client eligibility is indicative; the start RPC verifies policy and ledgers.
  bool get canStartSession =>
      (status == BookingStatus.upcoming ||
          (status == BookingStatus.pending &&
              (paymentMethod == 'cash' ||
                  hasVerifiedReservationDeposit ||
                  paymentAfterPlay))) &&
      paymentStatus != PaymentStatus.refunded &&
      (paymentStatus == PaymentStatus.paid ||
          isOpenTime ||
          paymentMethod == 'cash' ||
          hasVerifiedReservationDeposit ||
          (paymentAfterPlay &&
              selectedActivityId != null &&
              depositRequired == false &&
              confirmationStatus == 'confirmed'));

  bool get isManualTransfer {
    final pm = (paymentMethod ?? '').toLowerCase().trim();
    return pm == 'manual_transfer' ||
        pm == 'manual' ||
        pm == 'wallet' ||
        pm == 'vodafone_cash' ||
        pm == 'instapay';
  }

  bool get isWalletPayment => isManualTransfer;

  String get displayWalletInfo {
    if (senderWalletPhone != null && senderWalletPhone!.trim().isNotEmpty) {
      return senderWalletPhone!.trim();
    }
    if (userPhone != null && userPhone!.trim().isNotEmpty) {
      return userPhone!.trim();
    }
    return 'تحويل يدوي';
  }

  /// Calculates the exact start [DateTime] combining [date] and [startTime].
  DateTime? get startDateTime =>
      scheduledStartUtc?.toLocal() ?? BookingSchedule.startAt(date, startTime);

  /// Calculates the exact end [DateTime].
  /// Uses the server's booked end, which is updated after an extension.
  DateTime? get endDateTime {
    if (scheduledEndUtc != null) return scheduledEndUtc!.toLocal();
    final start = startDateTime;

    if (endTime.trim().isNotEmpty) {
      try {
        final cleanEndTime = endTime.trim();
        if (cleanEndTime.contains('T')) {
          final parsed = DateTime.tryParse(cleanEndTime);
          if (parsed != null) return parsed.toLocal();
        }
        var end = BookingSchedule.startAt(date, cleanEndTime);
        if (end == null) return null;
        if (start != null && !end.isAfter(start)) {
          end = end.add(const Duration(days: 1));
        }
        return end;
      } catch (_) {}
    }

    if (start == null) return null;
    return start.add(Duration(minutes: durationMinutes));
  }

  /// Only a server-confirmed start occupies a resource. A scheduled time does
  /// not start play, and overtime does not close a running session.
  bool isBookingActive([DateTime? now]) => status == BookingStatus.inProgress;

  /// Checks if the session or cash hold has expired.
  /// For pending bookings, uses [expiresAt] as hold expiration if available.
  /// For active/upcoming sessions, calculates end time + grace period.
  bool isSessionExpired([
    DateTime? now,
    Duration gracePeriod = const Duration(minutes: 5),
  ]) {
    final currentTime = (now ?? SessionClock.shared.now()).add(
      serverClockOffset,
    );
    final holdExpiry = expiresAt;
    if (status == BookingStatus.pending && holdExpiry != null) {
      return currentTime.isAfter(holdExpiry) ||
          currentTime.isAtSameMomentAs(holdExpiry);
    }
    if (isOpenEnded) return false;
    final end = endDateTime;
    if (end == null) return false;
    final endWithGrace = end.add(gracePeriod);
    return currentTime.isAfter(endWithGrace) ||
        currentTime.isAtSameMomentAs(endWithGrace);
  }

  /// Alias for checking if hold grace period has expired using [expiresAt] SSOT
  bool get isGraceExpired => isSessionExpired();

  /// Helper to get remaining duration based on real-world clock.
  Duration remainingDuration([DateTime? now]) {
    if (isOpenEnded) {
      final start = openTimeStartedAt ?? startDateTime;
      if (start == null) return Duration.zero;
      final currentTime = (now ?? SessionClock.shared.now()).add(
        serverClockOffset,
      );
      return currentTime.difference(start);
    }
    final end = endDateTime;
    if (end == null) return Duration.zero;
    final currentTime = (now ?? SessionClock.shared.now()).add(
      serverClockOffset,
    );
    return end.difference(currentTime);
  }
}
