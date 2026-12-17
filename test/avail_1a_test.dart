// FR-04 Room Availability: vacant = capacity - active allocations.
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_allocation/models/room.dart';
import 'package:hostel_allocation/utils/validators.dart';

void main() {
  group('calculateVacantBeds', () {
    test('empty room: all beds vacant (B-201, capacity 4)', () {
      expect(calculateVacantBeds(4, 0), 4);
    });

    test('partly filled room (A-101, capacity 3, 1 occupied)', () {
      expect(calculateVacantBeds(3, 1), 2);
    });

    test('full room returns 0 (A-102, capacity 2, 2 occupied)', () {
      expect(calculateVacantBeds(2, 2), 0);
      expect(isRoomFull(2, 2), isTrue);
    });

    test('never returns a negative number', () {
      expect(calculateVacantBeds(2, 5), 0);
    });

    test('room with a free bed is not full', () {
      expect(isRoomFull(3, 1), isFalse);
    });
  });

  group('Room model', () {
    test('full room shows the "Full" label', () {
      final room = Room(
          id: 2, hostelName: 'Hostel A', roomNo: 'A-102', capacity: 2, occupied: 2);
      expect(room.vacant, 0);
      expect(room.isFull, isTrue);
      expect(room.label, 'Hostel A - A-102 (Full)');
    });

    test('room with vacant beds shows the vacant count', () {
      final room = Room(
          id: 1, hostelName: 'Hostel A', roomNo: 'A-101', capacity: 3, occupied: 1);
      expect(room.vacant, 2);
      expect(room.label, 'Hostel A - A-101 (2 vacant)');
    });
  });
}
