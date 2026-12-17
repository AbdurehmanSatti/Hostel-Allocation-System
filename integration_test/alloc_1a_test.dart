// Assignment 4: ALLOC-1A on its own, because it needs a fresh seed
// (assigning S5 a bed changes Hostel A, which the other tests check).
//
// Run supabase/seed.sql in the Supabase SQL Editor first, then:
//
//   flutter test integration_test/alloc_1a_test.dart -d emulator-5554
//
// Prints "PASS ALLOC-1A" or "FAIL ALLOC-1A: <reason>".
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initSupabase);

  // --------------------------------------------------------------------
  // ALLOC-1A  Assign a bed to an approved applicant.
  //   1. Log in as admin01, Applications, open S5 (01-135232-105, Approved)
  //   2. Select room A-101 (2 vacant), Assign Bed
  //      -> success message, status "Allocated", bed shown in A-101
  //   3. Room Availability, Hostel A: A-101 occupancy goes from 1 to 2
  // --------------------------------------------------------------------
  testCase('ALLOC-1A', 'assign a bed to an approved applicant', (tester) async {
    await startApp(tester);
    await loginAdmin(tester);
    await openApplication(tester, '01-135232-105');
    expectStatus('Approved');

    await choose(tester, 'roomDropdown', 'Hostel A - A-101 (2 vacant)');
    await tapText(tester, 'Assign Bed');
    await waitForText(tester, 'Bed assigned successfully');
    await waitForText(tester, 'Allocated');
    await waitForText(tester, 'ALLOCATION');
    expectText('A-101', 'the assigned room');
    await pause(tester);

    // Details -> Applications -> Admin Dashboard -> Room Availability
    await goBack(tester);
    await goBack(tester);
    await waitForText(tester, 'Admin Dashboard');
    await tapText(tester, 'Room Availability');
    await waitForText(tester, 'Room A-101');
    expectText('Capacity: 3   Occupied: 2   Vacant: 1', 'A-101 occupancy +1');
    expectText('1 of 3 vacant', 'A-101 vacancy after assigning');
    await pause(tester);
  });
}
