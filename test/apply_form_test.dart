// FR-02 / FR-03 Apply for Hostel form (no network, services mocked).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_allocation/models/application.dart';
import 'package:hostel_allocation/screens/student/apply_screen.dart';
import 'package:hostel_allocation/services/app_exception.dart';
import 'package:hostel_allocation/utils/messages.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/mocks.dart';

void main() {
  late MockAuthService auth;
  late MockHostelService hostel;

  setUpAll(() => registerFallbackValue(fallbackInput()));

  setUp(() {
    auth = MockAuthService();
    hostel = MockHostelService();
  });

  Future<void> pumpForm(WidgetTester tester) async {
    await tester.pumpWidget(wrapWithServices(
      ApplyScreen(student: testStudent),
      auth: auth,
      hostel: hostel,
    ));
  }

  Future<void> tapSubmit(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('submitButton')));
    await tester.tap(find.byKey(const Key('submitButton')));
    await tester.pump();
  }

  /// Opens the dropdown with [key] and picks the option showing [option].
  Future<void> choose(WidgetTester tester, String key, String option) async {
    final dropdown = find.byKey(Key(key));
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last); // .last = item in the open menu
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
  }

  /// Fills every required field with valid values (Room Type and Expected
  /// stay keep their defaults). Hostel and contact can be left out.
  Future<void> fillForm(WidgetTester tester,
      {bool withHostel = true, bool withContact = true}) async {
    await type(tester, 'fullNameField', 'Zeeshan Aslam');
    await type(tester, 'fatherNameField', 'Muhammad Aslam');
    await choose(tester, 'genderField', 'Male');
    await type(tester, 'cnicField', '61101-1234501-1');
    await choose(tester, 'departmentField', 'BSIT');
    await choose(tester, 'semesterField', '4');
    await type(tester, 'cgpaField', '3.20');
    if (withHostel) await choose(tester, 'hostelPreferenceField', 'Hostel A');
    if (withContact) await type(tester, 'contactField', '03001234567');
    await type(tester, 'guardianNameField', 'Muhammad Aslam');
    await type(tester, 'guardianContactField', '03111234501');
    await type(tester, 'homeCityField', 'Islamabad');
    await type(tester, 'addressField', 'House 5, Street 10, G-10/3, Islamabad');
  }

  void verifyNeverSubmitted() {
    verifyNever(() => hostel.submitApplication(
          studentId: any(named: 'studentId'),
          input: any(named: 'input'),
        ));
  }

  String? textOf(WidgetTester tester, String key) => tester
      .widget<TextField>(find.descendant(
          of: find.byKey(Key(key)), matching: find.byType(TextField)))
      .controller
      ?.text;

  testWidgets('registration number is prefilled and read-only', (tester) async {
    await pumpForm(tester);

    expect(find.text('01-135232-101'), findsOneWidget);
    final field = tester.widget<TextField>(find.descendant(
        of: find.byKey(const Key('regNoField')), matching: find.byType(TextField)));
    expect(field.readOnly, isTrue);
  });

  testWidgets('other fields start empty; Room Type and Expected stay have defaults',
      (tester) async {
    await pumpForm(tester);

    // Nothing from the profile is prefilled.
    expect(find.text('Zeeshan Aslam'), findsNothing);
    expect(find.text('61101-1234501-1'), findsNothing);
    for (final key in [
      'fullNameField', 'fatherNameField', 'cnicField', 'cgpaField',
      'contactField', 'guardianNameField', 'guardianContactField',
      'homeCityField', 'addressField', 'medicalField',
    ]) {
      expect(textOf(tester, key), isEmpty, reason: key);
    }

    final roomType = tester.widget<DropdownButtonFormField<String>>(
        find.byKey(const Key('roomTypeField')));
    final stay = tester.widget<DropdownButtonFormField<int>>(
        find.byKey(const Key('expectedStayField')));
    final gender = tester.widget<DropdownButtonFormField<String>>(
        find.byKey(const Key('genderField')));
    expect(roomType.initialValue, 'Shared');
    expect(stay.initialValue, 2);
    expect(gender.initialValue, isNull);
  });

  testWidgets('empty form shows every required message and does not submit',
      (tester) async {
    await pumpForm(tester);
    await tapSubmit(tester);

    for (final message in [
      Messages.fullNameRequired,
      "Father's name is required",
      Messages.genderRequired,
      Messages.cnicRequired,
      Messages.departmentRequired,
      Messages.semesterRequired,
      Messages.cgpaRequired,
      'Hostel preference is required',
      'Contact number is required',
      Messages.guardianNameRequired,
      Messages.guardianContactRequired,
      Messages.homeCityRequired,
      Messages.addressRequired,
    ]) {
      expect(find.text(message), findsOneWidget, reason: message);
    }
    // These have defaults, so no error.
    expect(find.text(Messages.roomTypeRequired), findsNothing);
    expect(find.text(Messages.expectedStayRequired), findsNothing);
    verifyNeverSubmitted();
  });

  testWidgets('missing hostel and contact only show those two messages',
      (tester) async {
    await pumpForm(tester);
    await fillForm(tester, withHostel: false, withContact: false);
    await tapSubmit(tester);

    expect(find.text(Messages.hostelPreferenceRequired), findsOneWidget);
    expect(find.text(Messages.contactRequired), findsOneWidget);
    expect(find.text(Messages.fullNameRequired), findsNothing);
    expect(find.text(Messages.cnicRequired), findsNothing);
    verifyNeverSubmitted();
  });

  testWidgets('invalid CNIC and CGPA show format messages', (tester) async {
    await pumpForm(tester);
    await fillForm(tester);
    await type(tester, 'cnicField', '1234-567');
    await type(tester, 'cgpaField', '4.50');
    await tapSubmit(tester);

    expect(find.text('Enter a valid CNIC (12345-1234567-1)'), findsOneWidget);
    expect(find.text('CGPA must be between 0.00 and 4.00'), findsOneWidget);
    verifyNeverSubmitted();
  });

  testWidgets('duplicate pending application shows the FR-03 message',
      (tester) async {
    when(() => hostel.submitApplication(
          studentId: any(named: 'studentId'),
          input: any(named: 'input'),
        )).thenThrow(AppException(Messages.alreadyPending));

    await pumpForm(tester);
    await fillForm(tester);
    await tapSubmit(tester);

    expect(find.text('You already have a pending application'), findsOneWidget);
  });

  testWidgets('active allocation shows the FR-03 allocation message',
      (tester) async {
    when(() => hostel.submitApplication(
          studentId: any(named: 'studentId'),
          input: any(named: 'input'),
        )).thenThrow(AppException(Messages.alreadyAllocated));

    await pumpForm(tester);
    await fillForm(tester);
    await tapSubmit(tester);

    expect(find.text('You already have an active hostel allocation'),
        findsOneWidget);
  });

  testWidgets('valid form submits and shows "Application submitted" with Pending',
      (tester) async {
    when(() => hostel.submitApplication(
          studentId: any(named: 'studentId'),
          input: any(named: 'input'),
        )).thenAnswer((_) async {});
    when(() => hostel.getLatestApplication(testStudent.id))
        .thenAnswer((_) async => Application(
              id: 1,
              studentId: testStudent.id,
              regNo: testStudent.regNo!,
              fullName: 'Zeeshan Aslam',
              hostelPreference: 'Hostel A',
              contact: '03001234567',
              status: AppStatus.pending,
              createdAt: DateTime(2026, 1, 1),
            ));

    await pumpForm(tester);
    await fillForm(tester);
    await tester.ensureVisible(find.byKey(const Key('submitButton')));
    await tester.tap(find.byKey(const Key('submitButton')));
    await tester.pumpAndSettle();

    expect(find.text('Application submitted'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);

    final input = verify(() => hostel.submitApplication(
          studentId: testStudent.id,
          input: captureAny(named: 'input'),
        )).captured.single as ApplicationInput;
    expect(input.hostelPreference, 'Hostel A');
    expect(input.contact, '03001234567');
    expect(input.fullName, 'Zeeshan Aslam');
    expect(input.gender, 'Male');
    expect(input.cnic, '61101-1234501-1');
    expect(input.semester, 4);
    expect(input.cgpa, 3.20);
    expect(input.roomType, 'Shared'); // default
    expect(input.expectedStay, 2); // default
    expect(input.medicalNeeds, ''); // optional, left empty
  });
}
