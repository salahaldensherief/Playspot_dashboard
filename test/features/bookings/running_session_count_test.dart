import 'package:flutter_test/flutter_test.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_state.dart';

void main() {
  test(
    'scheduled reservations do not inflate running sessions; overtime remains active',
    () {
      Booking booking(String id, BookingStatus status) => Booking(
        id: id,
        userId: 'test',
        loungeId: 'branch',
        roomId: id,
        date: DateTime.now().add(const Duration(days: 1)),
        startTime: '12:00',
        endTime: '13:00',
        status: status,
        totalPrice: 100,
      );
      final state = BookingState(
        bookings: [
          booking('active', BookingStatus.inProgress),
          booking('scheduled', BookingStatus.upcoming),
          booking('ended', BookingStatus.completed),
        ],
      );
      expect(state.runningSessionCount, 1);
      expect(state.activeBookings.length, 2);
    },
  );
}
