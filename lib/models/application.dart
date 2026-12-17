import 'allocation.dart';

/// All possible application statuses (must match the database check).
class AppStatus {
  static const String pending = 'Pending';
  static const String approved = 'Approved';
  static const String rejected = 'Rejected';
  static const String allocated = 'Allocated';
  static const String cancellationRequested = 'Cancellation Requested';
  static const String cancelled = 'Cancelled';

  static const List<String> all = [
    pending, approved, allocated, rejected, cancellationRequested, cancelled,
  ];
}

// Dropdown values (must match the database checks in schema.sql).
const List<String> hostelNames = ['Hostel A', 'Hostel B', 'Hostel C', 'Hostel D'];
const List<String> genders = ['Male', 'Female'];
const List<String> departments = ['BSIT', 'BSCS', 'BSSE', 'BBA', 'BS Psychology'];
const List<String> roomTypes = ['Shared', 'Single'];
const List<int> semesters = [1, 2, 3, 4, 5, 6, 7, 8];

/// "Hostel C" -> "Hostel C (Boys)". Hostels A and B are shown as they are.
String hostelLabel(String name) {
  switch (name) {
    case 'Hostel C':
      return 'Hostel C (Boys)';
    case 'Hostel D':
      return 'Hostel D (Girls)';
    default:
      return name;
  }
}

/// The values a student enters on the Apply for Hostel form.
class ApplicationInput {
  final String fullName;
  final String fatherName;
  final String gender;
  final String cnic;
  final String department;
  final int semester;
  final double cgpa;
  final String hostelPreference;
  final String roomType;
  final int expectedStay;
  final String contact;
  final String guardianName;
  final String guardianContact;
  final String homeCity;
  final String permanentAddress;
  final String? medicalNeeds;

  ApplicationInput({
    required this.fullName,
    required this.fatherName,
    required this.gender,
    required this.cnic,
    required this.department,
    required this.semester,
    required this.cgpa,
    required this.hostelPreference,
    required this.roomType,
    required this.expectedStay,
    required this.contact,
    required this.guardianName,
    required this.guardianContact,
    required this.homeCity,
    required this.permanentAddress,
    this.medicalNeeds,
  });

  Map<String, dynamic> toInsertMap(String studentId) {
    final medical = medicalNeeds?.trim() ?? '';
    return {
      'student_id': studentId,
      'status': AppStatus.pending,
      'full_name': fullName.trim(),
      'father_name': fatherName.trim(),
      'gender': gender,
      'cnic': cnic.trim(),
      'department': department,
      'semester': semester,
      'cgpa': cgpa,
      'hostel_preference': hostelPreference,
      'room_type': roomType,
      'expected_stay': expectedStay,
      'contact': contact.trim(),
      'guardian_name': guardianName.trim(),
      'guardian_contact': guardianContact.trim(),
      'home_city': homeCity.trim(),
      'permanent_address': permanentAddress.trim(),
      'medical_needs': medical.isEmpty ? null : medical,
    };
  }
}

/// A row of the `applications` table, joined with the student's reg no and
/// the active allocation (if any).
class Application {
  final int id;
  final String studentId;
  final String regNo;
  final String fullName;
  final String fatherName;
  final String gender;
  final String cnic;
  final String department;
  final int? semester;
  final double? cgpa;
  final String hostelPreference;
  final String roomType;
  final int? expectedStay;
  final String contact;
  final String guardianName;
  final String guardianContact;
  final String homeCity;
  final String permanentAddress;
  final String? medicalNeeds;
  final String status;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime? cancellationRequestedAt;
  final Allocation? allocation; // active allocation
  final Allocation? lastAllocation; // latest allocation, active or not

  Application({
    required this.id,
    required this.studentId,
    required this.regNo,
    this.fullName = '',
    this.fatherName = '',
    this.gender = '',
    this.cnic = '',
    this.department = '',
    this.semester,
    this.cgpa,
    required this.hostelPreference,
    this.roomType = '',
    this.expectedStay,
    required this.contact,
    this.guardianName = '',
    this.guardianContact = '',
    this.homeCity = '',
    this.permanentAddress = '',
    this.medicalNeeds,
    required this.status,
    this.rejectionReason,
    required this.createdAt,
    this.cancellationRequestedAt,
    this.allocation,
    this.lastAllocation,
  });

  /// Name to show in lists (falls back to the reg no).
  String get displayName => fullName.isEmpty ? regNo : fullName;

  /// Expects:
  /// applications(*, profiles(reg_no, full_name), allocations(*, rooms(room_no, hostels(name))))
  factory Application.fromMap(Map<String, dynamic> map) {
    final profile = map['profiles'] as Map<String, dynamic>? ?? {};
    final allocations = (map['allocations'] as List<dynamic>? ?? [])
        .map((a) => Allocation.fromMap(a as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.id.compareTo(a.id)); // newest first
    final active = allocations.where((a) => a.active).toList();
    final cancelReq = map['cancellation_requested_at'] as String?;

    return Application(
      id: map['id'] as int,
      studentId: map['student_id'] as String,
      regNo: profile['reg_no'] as String? ?? '',
      fullName: map['full_name'] as String? ?? profile['full_name'] as String? ?? '',
      fatherName: map['father_name'] as String? ?? '',
      gender: map['gender'] as String? ?? '',
      cnic: map['cnic'] as String? ?? '',
      department: map['department'] as String? ?? '',
      semester: map['semester'] as int?,
      cgpa: (map['cgpa'] as num?)?.toDouble(),
      hostelPreference: map['hostel_preference'] as String,
      roomType: map['room_type'] as String? ?? '',
      expectedStay: map['expected_stay'] as int?,
      contact: map['contact'] as String,
      guardianName: map['guardian_name'] as String? ?? '',
      guardianContact: map['guardian_contact'] as String? ?? '',
      homeCity: map['home_city'] as String? ?? '',
      permanentAddress: map['permanent_address'] as String? ?? '',
      medicalNeeds: map['medical_needs'] as String?,
      status: map['status'] as String,
      rejectionReason: map['rejection_reason'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      cancellationRequestedAt: cancelReq == null ? null : DateTime.parse(cancelReq),
      allocation: active.isEmpty ? null : active.first,
      lastAllocation: allocations.isEmpty ? null : allocations.first,
    );
  }
}
