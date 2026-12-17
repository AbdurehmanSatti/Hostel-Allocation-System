import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_allocation/models/application.dart';
import 'package:hostel_allocation/models/room.dart';
import 'package:hostel_allocation/utils/messages.dart';
import 'package:hostel_allocation/utils/validators.dart';

void main() {
  group('Form validators', () {
    test('required field', () {
      expect(validateRequired(null), Messages.fieldRequired);
      expect(validateRequired(''), Messages.fieldRequired);
      expect(validateRequired('   '), Messages.fieldRequired);
      expect(validateRequired('01-135232-101'), isNull);
    });

    test('hostel preference', () {
      expect(validateHostelPreference(null), 'Hostel preference is required');
      expect(validateHostelPreference('Hostel A'), isNull);
    });

    test('contact number', () {
      expect(validateContactNumber(''), 'Contact number is required');
      expect(validateContactNumber('03001234567'), isNull);
    });

    test('rejection reason', () {
      expect(validateRejectionReason(' '), 'Rejection reason is required');
      expect(validateRejectionReason('Incomplete documents'), isNull);
    });
  });

  group('validateCnic', () {
    test('valid CNIC', () {
      expect(validateCnic('61101-1234501-1'), isNull);
      expect(validateCnic(' 35202-7834512-4 '), isNull); // trimmed
    });

    test('empty CNIC', () {
      expect(validateCnic(''), Messages.cnicRequired);
      expect(validateCnic(null), Messages.cnicRequired);
    });

    test('wrong format', () {
      const msg = 'Enter a valid CNIC (12345-1234567-1)';
      expect(validateCnic('6110112345011'), msg); // no dashes
      expect(validateCnic('6110-1234501-1'), msg); // 4 digits first
      expect(validateCnic('61101-123450-1'), msg); // 6 digits middle
      expect(validateCnic('61101-1234501-12'), msg); // 2 digits last
      expect(validateCnic('61101-12345O1-1'), msg); // letter O
    });
  });

  group('validateCgpa', () {
    test('valid values including the limits', () {
      expect(validateCgpa('0'), isNull);
      expect(validateCgpa('0.00'), isNull);
      expect(validateCgpa('3.5'), isNull);
      expect(validateCgpa('3.25'), isNull);
      expect(validateCgpa('4.00'), isNull);
    });

    test('empty CGPA', () {
      expect(validateCgpa(''), Messages.cgpaRequired);
    });

    test('out of range or bad format', () {
      const msg = 'CGPA must be between 0.00 and 4.00';
      expect(validateCgpa('4.01'), msg);
      expect(validateCgpa('5'), msg);
      expect(validateCgpa('-1'), msg);
      expect(validateCgpa('3.255'), msg); // 3 decimals
      expect(validateCgpa('abc'), msg);
    });
  });

  group('requiredText / requiredChoice', () {
    test("father's name", () {
      final validator = requiredText(Messages.fatherNameRequired);
      expect(validator(''), "Father's name is required");
      expect(validator('Raza Ali'), isNull);
    });

    test('dropdown selection', () {
      final validator = requiredChoice<int>(Messages.semesterRequired);
      expect(validator(null), 'Semester is required');
      expect(validator(3), isNull);
    });
  });

  group('loginIdToEmail', () {
    test('student reg no', () {
      expect(loginIdToEmail('01-135232-101'), '01-135232-101@has.test');
    });

    test('admin username, trimmed and lower-cased', () {
      expect(loginIdToEmail(' Admin01 '), 'admin01@has.test');
    });
  });

  group('checkDuplicateApplication (FR-03)', () {
    test('no previous application -> can apply', () {
      expect(checkDuplicateApplication([]), isNull);
    });

    test('pending -> blocked', () {
      expect(checkDuplicateApplication([AppStatus.pending]),
          'You already have a pending application');
    });

    test('approved -> blocked as pending', () {
      expect(checkDuplicateApplication([AppStatus.approved]),
          Messages.alreadyPending);
    });

    test('allocated -> blocked', () {
      expect(checkDuplicateApplication([AppStatus.allocated]),
          'You already have an active hostel allocation');
    });

    test('cancellation requested -> still an active allocation', () {
      expect(checkDuplicateApplication([AppStatus.cancellationRequested]),
          Messages.alreadyAllocated);
    });

    test('rejected or cancelled -> can apply again', () {
      expect(checkDuplicateApplication([AppStatus.rejected]), isNull);
      expect(checkDuplicateApplication([AppStatus.cancelled, AppStatus.rejected]),
          isNull);
    });
  });

  group('checkCanAssignBed (FR-06)', () {
    final freeRoom = Room(
        id: 1, hostelName: 'Hostel A', roomNo: 'A-101', capacity: 3, occupied: 1);
    final fullRoom = Room(
        id: 2, hostelName: 'Hostel A', roomNo: 'A-102', capacity: 2, occupied: 2);

    test('approved + free room -> ok', () {
      expect(checkCanAssignBed(AppStatus.approved, freeRoom), isNull);
    });

    test('approved + full room -> Room is full', () {
      expect(checkCanAssignBed(AppStatus.approved, fullRoom), 'Room is full');
    });

    test('not approved -> only approved message', () {
      expect(checkCanAssignBed(AppStatus.pending, freeRoom),
          'Only approved applicants can be assigned a bed');
    });
  });

  group('buildOccupancyReport (FR-08)', () {
    test('seed data gives Hostel A 3/2 and Hostel B 0/4', () {
      final rooms = [
        Room(id: 1, hostelName: 'Hostel A', roomNo: 'A-101', capacity: 3, occupied: 1),
        Room(id: 2, hostelName: 'Hostel A', roomNo: 'A-102', capacity: 2, occupied: 2),
        Room(id: 3, hostelName: 'Hostel B', roomNo: 'B-201', capacity: 4, occupied: 0),
      ];
      final report = buildOccupancyReport(rooms);

      expect(report.length, 2);
      expect(report[0].hostelName, 'Hostel A');
      expect(report[0].capacity, 5);
      expect(report[0].occupied, 3);
      expect(report[0].vacant, 2);
      expect(report[1].hostelName, 'Hostel B');
      expect(report[1].capacity, 4);
      expect(report[1].occupied, 0);
      expect(report[1].vacant, 4);
    });

    test('new hostels C and D do not change A and B', () {
      final rooms = [
        Room(id: 1, hostelName: 'Hostel A', roomNo: 'A-101', capacity: 3, occupied: 1),
        Room(id: 2, hostelName: 'Hostel A', roomNo: 'A-102', capacity: 2, occupied: 2),
        Room(id: 3, hostelName: 'Hostel B', roomNo: 'B-201', capacity: 4, occupied: 0),
        Room(id: 4, hostelName: 'Hostel C', roomNo: 'C-101', capacity: 2, occupied: 2),
        Room(id: 5, hostelName: 'Hostel D', roomNo: 'D-101', capacity: 4, occupied: 1),
      ];
      final report = buildOccupancyReport(rooms);

      expect(report.map((h) => h.hostelName),
          ['Hostel A', 'Hostel B', 'Hostel C', 'Hostel D']);
      expect(report[0].occupied, 3);
      expect(report[0].vacant, 2);
      expect(report[1].occupied, 0);
      expect(report[1].vacant, 4);
      expect(report[2].vacant, 0);
      expect(report[3].vacant, 3);
    });
  });
}
