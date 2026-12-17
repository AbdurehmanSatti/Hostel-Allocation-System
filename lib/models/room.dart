import '../utils/validators.dart';

/// A row of the `room_status` view (a room plus its active allocation count).
class Room {
  final int id;
  final String hostelName;
  final String roomNo;
  final int capacity;
  final int occupied; // number of active allocations

  Room({
    required this.id,
    required this.hostelName,
    required this.roomNo,
    required this.capacity,
    required this.occupied,
  });

  int get vacant => calculateVacantBeds(capacity, occupied);
  bool get isFull => isRoomFull(capacity, occupied);

  /// Text used in the room dropdown, e.g. "Hostel A - A-101 (2 vacant)".
  String get label =>
      '$hostelName - $roomNo (${isFull ? 'Full' : '$vacant vacant'})';

  factory Room.fromMap(Map<String, dynamic> map) {
    return Room(
      id: map['room_id'] as int,
      hostelName: map['hostel_name'] as String,
      roomNo: map['room_no'] as String,
      capacity: map['capacity'] as int,
      occupied: map['occupied'] as int,
    );
  }
}
