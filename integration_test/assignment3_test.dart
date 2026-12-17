// Assignment 4: automated run of the Assignment 3 test cases.
//
// Runs on the Android emulator against the Supabase test project in
// lib/config.dart. Reset the data first: run supabase/seed.sql in the
// Supabase SQL Editor. The tests run in the order below, because some of
// them change data that later tests depend on:
//
//   LOGIN-1A, LOGIN-1B, APPLY-1B, DUP-1A, DUP-1B, AVAIL-1A, ALLOC-1B,
//   REJ-1B, REP-1B, REP-1A, APPLY-1A, REJ-1A, CANC-1A, CANC-1B
//
// ALLOC-1A is in alloc_1a_test.dart (it needs a fresh seed).
//
//   flutter test integration_test/assignment3_test.dart -d emulator-5554
//
// Each test prints "PASS <ID>" or "FAIL <ID>: <reason>".
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initSupabase);

  // --------------------------------------------------------------------
  // LOGIN-1A  Valid login opens the correct dashboard; Logout returns to Login.
  //   1. Student option, reg no 01-135232-101, password Test@1234, Login
  //      -> Student Dashboard with Apply for Hostel, My Application, Logout
  //   2. Logout -> Login screen
  //   3. Admin option, username admin01, password Admin@1234, Login
  //      -> Admin Dashboard with the 4 admin options
  //   4. Logout -> Login screen
  // --------------------------------------------------------------------
  testCase('LOGIN-1A', 'valid student and admin login', (tester) async {
    await startApp(tester);

    await loginStudent(tester, '01-135232-101');
    for (final option in ['Apply for Hostel', 'My Application', 'Logout']) {
      expectText(option, 'Student Dashboard option');
    }
    expectNoText('Applications', 'no admin options on the Student Dashboard');
    await tapText(tester, 'Logout');
    await waitForKey(tester, 'loginButton', 'the Login screen after Logout');
    await pause(tester);

    await loginAdmin(tester);
    for (final option in [
      'Applications', 'Room Availability', 'Cancellation Requests', 'Occupancy Report',
    ]) {
      expectText(option, 'Admin Dashboard option');
    }
    await tapOn(tester, find.byTooltip('Logout'), 'the Logout button');
    await waitForKey(tester, 'loginButton', 'the Login screen after Logout');
  });

  // --------------------------------------------------------------------
  // LOGIN-1B  Invalid login is rejected with the exact messages.
  //   1. Empty fields, Login -> "This field is required" under both fields
  //   2. Student, 01-135232-101 / Wrong@123 -> "Invalid registration number or password"
  //   3. Admin, admin01 / Wrong@123 -> "Invalid admin credentials"
  //   4. Admin, 01-135232-101 / Test@1234 (a student account)
  //      -> "Invalid admin credentials", stays on the Login screen
  // --------------------------------------------------------------------
  testCase('LOGIN-1B', 'invalid login messages', (tester) async {
    await startApp(tester);

    await tapOn(tester, find.byKey(const Key('loginButton')), 'the Login button');
    final required = find.text('This field is required');
    if (required.evaluate().length != 2) {
      throw TestFailure('Expected "This field is required" under both fields, '
          'found ${required.evaluate().length}');
    }

    await enterLogin(tester, id: '01-135232-101', password: 'Wrong@123');
    await waitForText(tester, 'Invalid registration number or password');
    await pause(tester);

    await enterLogin(tester, id: 'admin01', password: 'Wrong@123', admin: true);
    await waitForText(tester, 'Invalid admin credentials');
    await waitForGone(tester, 'Invalid admin credentials'); // before the next check

    // Already on the Admin option: just type the student account.
    await type(tester, 'loginIdField', '01-135232-101');
    await type(tester, 'passwordField', 'Test@1234');
    await tapOn(tester, find.byKey(const Key('loginButton')), 'the Login button');
    await waitForText(tester, 'Invalid admin credentials');
    expectNoText('Admin Dashboard', 'a student account must not open the Admin Dashboard');
    expectNoText('Student Dashboard', 'the user must be signed out again');
  });

  // --------------------------------------------------------------------
  // APPLY-1B  Required-field validation on Apply for Hostel.
  //   1. Log in as S1 (01-135232-101), open Apply for Hostel
  //   2. Leave Hostel Preference and Contact Number empty, Submit
  //      -> "Hostel preference is required", "Contact number is required"
  //   3. Nothing is submitted (My Application still shows no application)
  // --------------------------------------------------------------------
  testCase('APPLY-1B', 'required field messages', (tester) async {
    await startApp(tester);
    await loginStudent(tester, '01-135232-101');
    await tapText(tester, 'Apply for Hostel');
    await waitForKey(tester, 'submitButton', 'the Apply for Hostel form');

    await submitApplication(tester);
    await waitForText(tester, 'Hostel preference is required');
    await waitForText(tester, 'Contact number is required');
    expectNoText('Application submitted', 'the form is invalid');
    await pause(tester);

    await goBack(tester);
    await tapText(tester, 'My Application');
    await waitForText(tester, 'You have not applied for a hostel yet');
  });

  // --------------------------------------------------------------------
  // DUP-1A  A student with a Pending application cannot apply again.
  //   1. Log in as S2 (01-135232-102, Pending in Hostel B)
  //   2. Apply for Hostel, Hostel B, contact 03001234502, Submit
  //      -> "You already have a pending application"
  // --------------------------------------------------------------------
  testCase('DUP-1A', 'pending application blocks a new one', (tester) async {
    await startApp(tester);
    await loginStudent(tester, '01-135232-102');
    await tapText(tester, 'Apply for Hostel');
    await waitForKey(tester, 'submitButton', 'the Apply for Hostel form');

    await fillApplicationForm(tester, s2Form,
        hostel: 'Hostel B', contact: '03001234502');
    await submitApplication(tester);
    await waitForText(tester, 'You already have a pending application');
    expectNoText('Application submitted', 'a duplicate must not be saved');
  });

  // --------------------------------------------------------------------
  // DUP-1B  A student with an active allocation cannot apply again.
  //   1. Log in as S3 (01-135232-103, Allocated in A-101)
  //   2. Apply for Hostel, Hostel A, contact 03001234503, Submit
  //      -> "You already have an active hostel allocation"
  // --------------------------------------------------------------------
  testCase('DUP-1B', 'active allocation blocks a new application', (tester) async {
    await startApp(tester);
    await loginStudent(tester, '01-135232-103');
    await tapText(tester, 'Apply for Hostel');
    await waitForKey(tester, 'submitButton', 'the Apply for Hostel form');

    await fillApplicationForm(tester, s3Form,
        hostel: 'Hostel A', contact: '03001234503');
    await submitApplication(tester);
    await waitForText(tester, 'You already have an active hostel allocation');
    expectNoText('Application submitted', 'a duplicate must not be saved');
  });

  // --------------------------------------------------------------------
  // AVAIL-1A  Room Availability shows capacity, occupied and vacant beds.
  //   1. Log in as admin01, open Room Availability, Hostel A
  //      -> A-101: capacity 3, occupied 1, vacant 2
  //      -> A-102: capacity 2, occupied 2, vacant 0, "Full"
  //   2. Select Hostel B -> B-201: capacity 4, occupied 0, vacant 4
  // --------------------------------------------------------------------
  testCase('AVAIL-1A', 'room availability per hostel', (tester) async {
    await startApp(tester);
    await loginAdmin(tester);
    await tapText(tester, 'Room Availability');
    await waitForText(tester, 'Room A-101');
    await pause(tester);

    expectText('Capacity: 3   Occupied: 1   Vacant: 2', 'A-101 counts');
    expectText('2 of 3 vacant', 'A-101 vacancy');
    expectText('Capacity: 2   Occupied: 2   Vacant: 0', 'A-102 counts');
    expectText('Full', 'A-102 is full');

    await tapOn(tester, find.byKey(const Key('tab_Hostel B')), 'the Hostel B tab');
    await waitForText(tester, 'Room B-201');
    expectText('Capacity: 4   Occupied: 0   Vacant: 4', 'B-201 counts');
    expectText('4 of 4 vacant', 'B-201 vacancy');
  });

  // --------------------------------------------------------------------
  // ALLOC-1B  A bed cannot be assigned in a full room.
  //   1. Log in as admin01, Applications, open S5 (01-135232-105, Approved)
  //   2. Select room A-102 (full), Assign Bed -> "Room is full"
  //   3. Nothing changes: S5 is still Approved with no bed
  // --------------------------------------------------------------------
  testCase('ALLOC-1B', 'full room is refused', (tester) async {
    await startApp(tester);
    await loginAdmin(tester);
    await openApplication(tester, '01-135232-105');
    expectStatus('Approved');

    await choose(tester, 'roomDropdown', 'Hostel A - A-102 (Full)');
    await tapText(tester, 'Assign Bed');
    await waitForText(tester, 'Room is full');
    await pause(tester);
    expectStatus('Approved');
    expectNoText('ALLOCATION', 'no bed may be assigned');
  });

  // --------------------------------------------------------------------
  // REJ-1B  Rejecting without a reason is not allowed.
  //   1. Log in as admin01, open S2 (01-135232-102, Pending)
  //   2. Reject, leave the reason empty, Reject
  //      -> "Rejection reason is required"
  //   3. Cancel: the status stays Pending
  // --------------------------------------------------------------------
  testCase('REJ-1B', 'empty rejection reason', (tester) async {
    await startApp(tester);
    await loginAdmin(tester);
    await openApplication(tester, '01-135232-102');
    expectStatus('Pending');

    await tapText(tester, 'Reject');
    await waitForText(tester, 'Reject Application');
    await tapOn(
        tester,
        find.descendant(of: find.byType(AlertDialog), matching: find.text('Reject')),
        'the Reject button in the dialog');
    await waitForText(tester, 'Rejection reason is required');
    await pause(tester);

    await tapText(tester, 'Cancel');
    await waitForGone(tester, 'Reject Application');
    expectStatus('Pending');
    expectNoText('Application rejected', 'the application must not be rejected');
  });

  // --------------------------------------------------------------------
  // REP-1B  Occupancy Report for Hostel B (no allocations).
  //   1. Log in as admin01, open Occupancy Report
  //      -> Hostel B: capacity 4, 0 occupied, 4 vacant
  // --------------------------------------------------------------------
  testCase('REP-1B', 'occupancy report Hostel B', (tester) async {
    await startApp(tester);
    await loginAdmin(tester);
    await tapText(tester, 'Occupancy Report');
    await waitForText(tester, 'Hostel B');
    await pause(tester);
    expectText('0 / 4 occupied  ·  4 vacant', 'Hostel B: 0 occupied, 4 vacant');
  });

  // --------------------------------------------------------------------
  // REP-1A  Occupancy Report for Hostel A.
  //   1. Log in as admin01, open Occupancy Report
  //      -> Hostel A: capacity 5, 3 occupied, 2 vacant
  // --------------------------------------------------------------------
  testCase('REP-1A', 'occupancy report Hostel A', (tester) async {
    await startApp(tester);
    await loginAdmin(tester);
    await tapText(tester, 'Occupancy Report');
    await waitForText(tester, 'Hostel A');
    await pause(tester);
    expectText('3 / 5 occupied  ·  2 vacant', 'Hostel A: 3 occupied, 2 vacant');
  });

  // --------------------------------------------------------------------
  // APPLY-1A  A student with no application applies successfully.
  //   1. Log in as S1 (01-135232-101), Apply for Hostel
  //   2. Hostel A, contact 03001234501 (other fields: S1's details), Submit
  //      -> "Application submitted", status "Pending"
  // --------------------------------------------------------------------
  testCase('APPLY-1A', 'successful application', (tester) async {
    await startApp(tester);
    await loginStudent(tester, '01-135232-101');
    await tapText(tester, 'Apply for Hostel');
    await waitForKey(tester, 'submitButton', 'the Apply for Hostel form');

    await fillApplicationForm(tester, s1Form,
        hostel: 'Hostel A', contact: '03001234501');
    await submitApplication(tester);
    await waitForText(tester, 'Application submitted');
    await waitForText(tester, 'Pending');
    await pause(tester);
  });

  // --------------------------------------------------------------------
  // REJ-1A  Rejecting with a reason.
  //   1. Log in as admin01, open S2 (01-135232-102, Pending)
  //   2. Reject, reason "Incomplete documents", Reject
  //      -> "Application rejected", status "Rejected", reason saved and shown
  // --------------------------------------------------------------------
  testCase('REJ-1A', 'reject with a reason', (tester) async {
    await startApp(tester);
    await loginAdmin(tester);
    await openApplication(tester, '01-135232-102');
    expectStatus('Pending');

    await tapText(tester, 'Reject');
    await waitForText(tester, 'Reject Application');
    await type(tester, 'rejectionReasonField', 'Incomplete documents');
    await tapOn(
        tester,
        find.descendant(of: find.byType(AlertDialog), matching: find.text('Reject')),
        'the Reject button in the dialog');
    await waitForText(tester, 'Application rejected');
    await waitForText(tester, 'Rejected');
    await waitForText(tester, 'Incomplete documents');
    await pause(tester);
  });

  // --------------------------------------------------------------------
  // CANC-1A  Student requests cancellation of an allocation.
  //   1. Log in as S3 (01-135232-103, Allocated in A-101), My Application
  //   2. Request Cancellation, Confirm
  //      -> status "Cancellation Requested"; the bed (A-101) is NOT released
  // --------------------------------------------------------------------
  testCase('CANC-1A', 'student requests cancellation', (tester) async {
    await startApp(tester);
    await loginStudent(tester, '01-135232-103');
    await tapText(tester, 'My Application');
    await waitForText(tester, 'Request Cancellation');
    await pause(tester);

    await tapText(tester, 'Request Cancellation');
    await waitForText(tester, 'Confirm');
    await tapText(tester, 'Confirm');
    await waitForText(tester, 'Cancellation requested');
    await waitForText(tester, 'Cancellation Requested');
    await waitForText(tester, 'A-101'); // bed still shown = not released
    await pause(tester);
  });

  // --------------------------------------------------------------------
  // CANC-1B  Admin confirms the cancellation; the bed is released.
  //   1. Log in as admin01, Cancellation Requests, open S3 (Faisal Mustafa)
  //   2. Confirm Cancellation -> "Cancellation confirmed"
  //   3. Room Availability, Hostel A: A-101 vacant goes from 2 to 3
  //   4. Applications: S3 status is "Cancelled"
  // --------------------------------------------------------------------
  testCase('CANC-1B', 'admin confirms cancellation', (tester) async {
    await startApp(tester);
    await loginAdmin(tester);
    await tapText(tester, 'Cancellation Requests');
    await waitForText(tester, 'Faisal Mustafa');
    await tapText(tester, 'Faisal Mustafa');
    await waitForText(tester, 'Confirm Cancellation');
    await pause(tester);

    await tapText(tester, 'Confirm Cancellation');
    await waitForText(tester, 'Cancellation confirmed');
    await pause(tester);

    // Back on the list -> back to the dashboard -> Room Availability
    await goBack(tester);
    await waitForText(tester, 'Admin Dashboard');
    await tapText(tester, 'Room Availability');
    await waitForText(tester, 'Room A-101');
    expectText('Capacity: 3   Occupied: 0   Vacant: 3', 'A-101 after release');
    expectText('3 of 3 vacant', 'A-101 vacant +1');
    await pause(tester);

    await goBack(tester);
    await waitForText(tester, 'Admin Dashboard');
    await openApplication(tester, '01-135232-103');
    expectStatus('Cancelled');
  });
}
