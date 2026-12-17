import 'package:flutter/material.dart';
import 'package:hostel_allocation/models/application.dart';
import 'package:hostel_allocation/models/student.dart';
import 'package:hostel_allocation/services/auth_service.dart';
import 'package:hostel_allocation/services/hostel_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:hostel_allocation/theme/app_theme.dart';
import 'package:provider/provider.dart';

import 'sample_data.dart';

class MockAuthService extends Mock implements AuthService {}

class MockHostelService extends Mock implements HostelService {}

/// Test student S1 (no application), with the profile from seed.sql.
final testStudent = Student(
  id: '00000000-0000-0000-0000-000000000101',
  role: 'student',
  regNo: '01-135232-101',
  fullName: 'Zeeshan Aslam',
  fatherName: 'Muhammad Aslam',
  gender: 'Male',
  cnic: '61101-1234501-1',
  department: 'BSIT',
  semester: 4,
  cgpa: 3.20,
  guardianName: 'Muhammad Aslam',
  guardianContact: '03111234501',
  homeCity: 'Islamabad',
  permanentAddress: 'House 5, Street 10, G-10/3, Islamabad',
);

/// Needed by mocktail for `any(named: 'input')`.
ApplicationInput fallbackInput() => ApplicationInput(
      fullName: '',
      fatherName: '',
      gender: 'Male',
      cnic: '',
      department: 'BSIT',
      semester: 1,
      cgpa: 0,
      hostelPreference: 'Hostel A',
      roomType: 'Shared',
      expectedStay: 1,
      contact: '',
      guardianName: '',
      guardianContact: '',
      homeCity: '',
      permanentAddress: '',
    );

/// Puts [child] inside a MaterialApp (with the app theme) and the mocked
/// services, so a single screen can be tested on its own.
Widget wrapWithServices(
  Widget child, {
  required AuthService auth,
  required HostelService hostel,
}) {
  return MultiProvider(
    providers: [
      Provider<AuthService>.value(value: auth),
      Provider<HostelService>.value(value: hostel),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: child,
    ),
  );
}

/// Makes [hostel] return the sample data from sample_data.dart.
void stubSampleData(MockHostelService hostel) {
  when(() => hostel.getAllApplications())
      .thenAnswer((_) async => sampleApplications);
  // getRooms() -> all rooms, getRooms(hostelName: X) -> rooms of X.
  when(() => hostel.getRooms(hostelName: any(named: 'hostelName')))
      .thenAnswer((invocation) async {
    final name = invocation.namedArguments[#hostelName] as String?;
    return name == null
        ? sampleRooms
        : sampleRooms.where((r) => r.hostelName == name).toList();
  });
  when(() => hostel.getCancellationRequests()).thenAnswer((_) async =>
      sampleApplications
          .where((a) => a.status == AppStatus.cancellationRequested)
          .toList());
}
