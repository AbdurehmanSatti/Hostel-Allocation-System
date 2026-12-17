import '../config.dart';
import '../models/application.dart';
import '../models/room.dart';
import 'messages.dart';

// ---------------------------------------------------------------------------
// Form validators. Each returns an error message, or null when the value is OK.
// ---------------------------------------------------------------------------

bool _isEmpty(String? value) => value == null || value.trim().isEmpty;

/// Login fields (Registration Number / Username / Password).
String? validateRequired(String? value) =>
    _isEmpty(value) ? Messages.fieldRequired : null;

String? validateHostelPreference(String? value) =>
    _isEmpty(value) ? Messages.hostelPreferenceRequired : null;

String? validateContactNumber(String? value) =>
    _isEmpty(value) ? Messages.contactRequired : null;

String? validateRejectionReason(String? value) =>
    _isEmpty(value) ? Messages.rejectionReasonRequired : null;

/// Returns [message] when the text is empty, otherwise null.
String? Function(String?) requiredText(String message) =>
    (value) => _isEmpty(value) ? message : null;

/// Returns [message] when nothing is selected in a dropdown.
String? Function(T?) requiredChoice<T>(String message) =>
    (value) => value == null ? message : null;

final RegExp _cnicPattern = RegExp(r'^\d{5}-\d{7}-\d$');

/// CNIC must look like 12345-1234567-1.
String? validateCnic(String? value) {
  if (_isEmpty(value)) return Messages.cnicRequired;
  if (!_cnicPattern.hasMatch(value!.trim())) return Messages.invalidCnic;
  return null;
}

final RegExp _cgpaPattern = RegExp(r'^\d+(\.\d{1,2})?$');

/// CGPA must be a number from 0.00 to 4.00 (at most 2 decimals).
String? validateCgpa(String? value) {
  if (_isEmpty(value)) return Messages.cgpaRequired;
  final text = value!.trim();
  final cgpa = double.tryParse(text);
  if (!_cgpaPattern.hasMatch(text) || cgpa == null || cgpa < 0 || cgpa > 4) {
    return Messages.invalidCgpa;
  }
  return null;
}

// ---------------------------------------------------------------------------
// Business rules as pure functions (easy to unit test).
// ---------------------------------------------------------------------------

/// Turns a registration number or admin username into the internal
/// Supabase Auth email, e.g. 01-135232-101 -> 01-135232-101@has.test
String loginIdToEmail(String loginId) =>
    '${loginId.trim().toLowerCase()}@${Config.emailDomain}';

/// Vacant beds = capacity - active allocations. Never below 0.
int calculateVacantBeds(int capacity, int activeAllocations) {
  final vacant = capacity - activeAllocations;
  return vacant < 0 ? 0 : vacant;
}

bool isRoomFull(int capacity, int activeAllocations) =>
    calculateVacantBeds(capacity, activeAllocations) == 0;

/// FR-03 duplicate rule. Given the statuses of all the student's previous
/// applications, returns the error message, or null if they may apply.
String? checkDuplicateApplication(List<String> existingStatuses) {
  for (final status in existingStatuses) {
    if (status == AppStatus.allocated ||
        status == AppStatus.cancellationRequested) {
      return Messages.alreadyAllocated;
    }
  }
  for (final status in existingStatuses) {
    if (status == AppStatus.pending || status == AppStatus.approved) {
      return Messages.alreadyPending;
    }
  }
  return null; // none, or only Rejected / Cancelled -> can apply again
}

/// FR-06 bed assignment check done in the app before calling the database.
/// The database function assign_bed does the same checks again.
String? checkCanAssignBed(String applicationStatus, Room room) {
  if (applicationStatus != AppStatus.approved) {
    return Messages.onlyApprovedCanBeAssigned;
  }
  if (room.isFull) return Messages.roomFull;
  return null;
}

/// One row of the Occupancy Report (FR-08).
class HostelOccupancy {
  final String hostelName;
  final int capacity;
  final int occupied;

  HostelOccupancy(this.hostelName, this.capacity, this.occupied);

  int get vacant => calculateVacantBeds(capacity, occupied);
}

/// Adds up the rooms of each hostel. Result is sorted by hostel name.
List<HostelOccupancy> buildOccupancyReport(List<Room> rooms) {
  final capacity = <String, int>{};
  final occupied = <String, int>{};
  for (final room in rooms) {
    capacity[room.hostelName] = (capacity[room.hostelName] ?? 0) + room.capacity;
    occupied[room.hostelName] = (occupied[room.hostelName] ?? 0) + room.occupied;
  }
  final names = capacity.keys.toList()..sort();
  return [
    for (final name in names)
      HostelOccupancy(name, capacity[name]!, occupied[name]!),
  ];
}
