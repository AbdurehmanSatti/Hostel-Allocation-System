// End-to-end flow against the REAL Supabase project in lib/config.dart:
// S1 (01-135232-101, no application) logs in, applies for Hostel A and
// sees status "Pending".
//
// Run seed.sql first (S1 must have no application), then:
//   flutter test integration_test/student_apply_flow_test.dart -d <emulator-id>
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_allocation/main.dart' as app;
import 'package:integration_test/integration_test.dart';

/// Pumps frames until [finder] appears (network calls take real time).
Future<void> pumpUntilFound(WidgetTester tester, Finder finder,
    {Duration timeout = const Duration(seconds: 20)}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 200));
    if (finder.evaluate().isNotEmpty) return;
  }
  throw TestFailure('Timed out waiting for $finder');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('student logs in, applies and sees Pending', (tester) async {
    await app.main();
    await tester.pumpAndSettle();

    // Login as S1
    await tester.enterText(find.byKey(const Key('loginIdField')), '01-135232-101');
    await tester.enterText(find.byKey(const Key('passwordField')), 'Test@1234');
    await tester.tap(find.byKey(const Key('loginButton')));
    await pumpUntilFound(tester, find.text('Student Dashboard'));

    // Apply for Hostel
    await tester.tap(find.text('Apply for Hostel'));
    await tester.pumpAndSettle();
    // Only the Registration Number is prefilled, so fill in everything else.
    // (Room Type and Expected stay keep their defaults: Shared, 2.)
    Future<void> type(String key, String text) async {
      final field = find.byKey(Key(key));
      await tester.ensureVisible(field);
      await tester.enterText(field, text);
    }

    Future<void> choose(String key, String option) async {
      final dropdown = find.byKey(Key(key));
      await tester.ensureVisible(dropdown);
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text(option).last);
      await tester.pumpAndSettle();
    }

    await type('fullNameField', 'Zeeshan Aslam');
    await type('fatherNameField', 'Muhammad Aslam');
    await choose('genderField', 'Male');
    await type('cnicField', '61101-1234501-1');
    await choose('departmentField', 'BSIT');
    await choose('semesterField', '4');
    await type('cgpaField', '3.20');
    await choose('hostelPreferenceField', 'Hostel A');
    await type('contactField', '03001234501');
    await type('guardianNameField', 'Muhammad Aslam');
    await type('guardianContactField', '03111234501');
    await type('homeCityField', 'Islamabad');
    await type('addressField', 'House 5, Street 10, G-10/3, Islamabad');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final submit = find.byKey(const Key('submitButton'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);

    // Message and new status
    await pumpUntilFound(tester, find.text('Application submitted'));
    await pumpUntilFound(tester, find.text('Pending'));
    expect(find.text('My Application'), findsOneWidget);
    expect(find.text('Hostel A'), findsWidgets);
  });
}
