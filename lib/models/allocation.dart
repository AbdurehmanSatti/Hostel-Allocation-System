/// A row of the `allocations` table, joined with its room and hostel.
class Allocation {
  final int id;
  final int applicationId;
  final int roomId;
  final String roomNo;
  final String hostelName;
  final int bedNo;
  final bool active;
  final DateTime? createdAt;

  Allocation({
    required this.id,
    required this.applicationId,
    required this.roomId,
    required this.roomNo,
    required this.hostelName,
    required this.bedNo,
    required this.active,
    this.createdAt,
  });

  /// Expects: allocations(*, rooms(room_no, hostels(name)))
  factory Allocation.fromMap(Map<String, dynamic> map) {
    final room = map['rooms'] as Map<String, dynamic>? ?? {};
    final hostel = room['hostels'] as Map<String, dynamic>? ?? {};
    final created = map['created_at'] as String?;
    return Allocation(
      id: map['id'] as int,
      applicationId: map['application_id'] as int,
      roomId: map['room_id'] as int,
      roomNo: room['room_no'] as String? ?? '',
      hostelName: hostel['name'] as String? ?? '',
      bedNo: map['bed_no'] as int,
      active: map['active'] as bool,
      createdAt: created == null ? null : DateTime.parse(created),
    );
  }
}
