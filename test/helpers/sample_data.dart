// Sample data taken from supabase/seed.sql, used by the smoke and
// screenshot tests so screens look the way they do with the real seed.
import 'package:hostel_allocation/models/allocation.dart';
import 'package:hostel_allocation/models/application.dart';
import 'package:hostel_allocation/models/room.dart';

Allocation _bed(int appId, String hostel, String room, int bed, DateTime on,
        {bool active = true}) =>
    Allocation(
      id: appId,
      applicationId: appId,
      roomId: 0,
      roomNo: room,
      hostelName: hostel,
      bedNo: bed,
      active: active,
      createdAt: on,
    );

Application _app(
  int id,
  int regNo,
  String name,
  String father,
  String gender,
  String dept,
  int semester,
  double cgpa,
  String city,
  String status,
  String hostel,
  DateTime created, {
  String? reason,
  String? medical,
  Allocation? bed,
  DateTime? cancelRequested,
}) =>
    Application(
      id: id,
      studentId: 'student-$regNo',
      regNo: '01-135232-$regNo',
      fullName: name,
      fatherName: father,
      gender: gender,
      cnic: '35202-${(4400000 + regNo * 731).toString().padLeft(7, '0')}-${gender == 'Male' ? 1 : 2}',
      department: dept,
      semester: semester,
      cgpa: cgpa,
      hostelPreference: hostel,
      roomType: 'Shared',
      expectedStay: 4,
      contact: '0300${(1234500 + regNo).toString()}',
      guardianName: father,
      guardianContact: '0311${(1234500 + regNo).toString()}',
      homeCity: city,
      permanentAddress: 'House ${regNo % 60 + 3}, Street ${regNo % 12 + 1}, $city',
      medicalNeeds: medical,
      status: status,
      rejectionReason: reason,
      createdAt: created,
      cancellationRequestedAt: cancelRequested,
      allocation: bed != null && bed.active ? bed : null,
      lastAllocation: bed,
    );

DateTime _d(int day) => DateTime(2026, 11, day, 10, 30);

/// Newest first, like HostelService.getAllApplications().
final sampleApplications = <Application>[
  _app(1, 102, 'Sadia Rehman', 'Abdul Rehman', 'Female', 'BSCS', 3, 3.45, 'Lahore',
      AppStatus.pending, 'Hostel B', _d(30)),
  _app(2, 103, 'Faisal Mustafa', 'Ghulam Mustafa', 'Male', 'BSSE', 5, 3.10, 'Peshawar',
      AppStatus.allocated, 'Hostel A', _d(30),
      bed: _bed(2, 'Hostel A', 'A-101', 1, _d(30))),
  _app(3, 104, 'Rimsha Nazir', 'Nazir Ahmed', 'Female', 'BBA', 2, 2.85, 'Multan',
      AppStatus.rejected, 'Hostel A', _d(29),
      reason: 'Eligibility documents not verified'),
  _app(4, 105, 'Asad Shaukat', 'Shaukat Ali', 'Male', 'BS Psychology', 6, 3.60, 'Quetta',
      AppStatus.approved, 'Hostel A', _d(29)),
  _app(5, 108, 'Ahmed Raza', 'Raza Ali', 'Male', 'BSCS', 3, 3.42, 'Islamabad',
      AppStatus.pending, 'Hostel C', _d(28)),
  _app(6, 109, 'Ayesha Siddiqui', 'Kamran Siddiqui', 'Female', 'BSIT', 2, 3.67, 'Lahore',
      AppStatus.pending, 'Hostel D', _d(27)),
  _app(7, 111, 'Fatima Noor', 'Noor Muhammad', 'Female', 'BS Psychology', 4, 3.81, 'Multan',
      AppStatus.pending, 'Hostel D', _d(25),
      medical: 'Mild asthma, prefers a well-ventilated room'),
  _app(8, 116, 'Hassan Javed', 'Javed Akhtar', 'Male', 'BSCS', 4, 3.38, 'Lahore',
      AppStatus.approved, 'Hostel C', _d(18)),
  _app(9, 121, 'Sana Malik', 'Asif Malik', 'Female', 'BS Psychology', 2, 3.15, 'Islamabad',
      AppStatus.rejected, 'Hostel D', _d(11),
      reason: 'Single rooms are reserved for final-year students'),
  _app(10, 124, 'Ali Haider', 'Haider Abbas', 'Male', 'BSCS', 6, 3.48, 'Peshawar',
      AppStatus.allocated, 'Hostel C', _d(3),
      bed: _bed(10, 'Hostel C', 'C-101', 1, _d(6))),
  _app(11, 133, 'Junaid Shah', 'Akbar Shah', 'Male', 'BSIT', 7, 3.18, 'Swat',
      AppStatus.cancellationRequested, 'Hostel C', _d(1),
      bed: _bed(11, 'Hostel C', 'C-104', 2, _d(4)), cancelRequested: _d(26)),
  _app(12, 134, 'Areeba Zafar', 'Zafar Hussain', 'Female', 'BSCS', 5, 3.66, 'Hyderabad',
      AppStatus.cancellationRequested, 'Hostel D', _d(2),
      bed: _bed(12, 'Hostel D', 'D-102', 2, _d(5)), cancelRequested: _d(27)),
  _app(13, 135, 'Kamran Yousaf', 'Muhammad Yousaf', 'Male', 'BSSE', 8, 3.35,
      'Dera Ismail Khan', AppStatus.cancelled, 'Hostel C', _d(1),
      bed: _bed(13, 'Hostel C', 'C-103', 1, _d(4), active: false),
      cancelRequested: _d(21)),
];

Room _room(int id, String hostel, String no, int capacity, int occupied) =>
    Room(id: id, hostelName: hostel, roomNo: no, capacity: capacity, occupied: occupied);

/// All rooms from the seed with their occupancy.
final sampleRooms = <Room>[
  _room(1, 'Hostel A', 'A-101', 3, 1),
  _room(2, 'Hostel A', 'A-102', 2, 2),
  _room(3, 'Hostel B', 'B-201', 4, 0),
  _room(4, 'Hostel C', 'C-101', 2, 2),
  _room(5, 'Hostel C', 'C-102', 3, 1),
  _room(6, 'Hostel C', 'C-103', 4, 0),
  _room(7, 'Hostel C', 'C-104', 2, 2),
  _room(8, 'Hostel C', 'C-201', 3, 1),
  _room(9, 'Hostel C', 'C-202', 4, 0),
  _room(10, 'Hostel C', 'C-203', 2, 0),
  _room(11, 'Hostel D', 'D-101', 2, 2),
  _room(12, 'Hostel D', 'D-102', 3, 2),
  _room(13, 'Hostel D', 'D-103', 4, 0),
  _room(14, 'Hostel D', 'D-104', 2, 0),
  _room(15, 'Hostel D', 'D-201', 3, 1),
  _room(16, 'Hostel D', 'D-202', 4, 0),
  _room(17, 'Hostel D', 'D-203', 2, 0),
];

Application sampleWithStatus(String status) =>
    sampleApplications.firstWhere((a) => a.status == status);
