import 'package:equatable/equatable.dart';

class ShiftEntity extends Equatable {
  final bool financialsVisible;
  final String id;
  final String? loungeId;
  final String cashierId;
  final String? cashierName;
  final double startingCash;
  final double? cashRevenue;
  final double? digitalRevenue;
  final double? expensesTotal;
  final double? cashDropsTotal;
  final double? expectedCash;
  final double? actualCash;
  final double? discrepancy;
  final String status; // 'open' or 'closed'
  final DateTime startTime;
  final DateTime? endTime;
  final String? notes;
  final bool isApproved;
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? managerNotes;

  String get staffId => cashierId;
  double? get actualCashCounted => actualCash;
  double? get difference => discrepancy;
  DateTime get createdAt => startTime;

  static int _toPiastres(double? amount) =>
      amount == null ? 0 : (amount * 100).round();

  static double _fromPiastres(int piastres) => piastres / 100.0;

  /// Exact integer-piastre total revenue (no floating-point drift).
  double get totalRevenue =>
      _fromPiastres(_toPiastres(cashRevenue) + _toPiastres(digitalRevenue));

  /// Server-authoritative expected cash. Uses the server's `expected_cash`
  /// directly whenever present; falls back to integer-piastre arithmetic only
  /// when the server has not yet finalized the shift.
  double get calculatedExpectedCash {
    if (expectedCash != null) {
      return _fromPiastres(_toPiastres(expectedCash));
    }
    return _fromPiastres(
      _toPiastres(startingCash) +
          _toPiastres(cashRevenue) -
          _toPiastres(expensesTotal) -
          _toPiastres(cashDropsTotal),
    );
  }

  /// Server-authoritative discrepancy (`difference` from the shift RPC).
  /// Never overrides or recomputes a server-provided discrepancy in the UI.
  double get calculatedDiscrepancy {
    if (discrepancy != null) {
      return _fromPiastres(_toPiastres(discrepancy));
    }
    if (actualCash == null || expectedCash == null) return 0.0;
    return _fromPiastres(_toPiastres(actualCash) - _toPiastres(expectedCash));
  }

  const ShiftEntity({
    this.financialsVisible = true,
    required this.id,
    this.loungeId,
    required this.cashierId,
    this.cashierName,
    required this.startingCash,
    this.cashRevenue,
    this.digitalRevenue,
    this.expensesTotal,
    this.cashDropsTotal,
    this.expectedCash,
    this.actualCash,
    this.discrepancy,
    required this.status,
    required this.startTime,
    this.endTime,
    this.notes,
    this.isApproved = false,
    this.approvedBy,
    this.approvedAt,
    this.managerNotes,
  });

  @override
  List<Object?> get props => [
    financialsVisible,
    id,
    loungeId,
    cashierId,
    cashierName,
    startingCash,
    cashRevenue,
    digitalRevenue,
    expensesTotal,
    cashDropsTotal,
    expectedCash,
    actualCash,
    discrepancy,
    status,
    startTime,
    endTime,
    notes,
    isApproved,
    approvedBy,
    approvedAt,
    managerNotes,
  ];
}
