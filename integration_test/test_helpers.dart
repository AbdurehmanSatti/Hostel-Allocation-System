// Shared helpers for the Assignment 3 integration tests.
// (This file has no "_test" suffix, so it is not run as a test itself.)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_allocation/config.dart';
import 'package:hostel_allocation/main.dart';
import 'package:hostel_allocation/services/auth_service.dart';
import 'package:hostel_allocation/services/hostel_service.dart';
import 'package:hostel_allocation/widgets/grouped_list.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Pause between steps so the run is easy to follow in a screen recording.
const Duration stepPause = Duration(seconds: 1);

/// How long to wait for something to appear (network calls take real time).
const Duration waitTimeout = Duration(seconds: 20);

// ------------------------------------------------------------------ setup

bool _supabaseReady = false;

/// Connects to the Supabase project in lib/config.dart (once per file).
Future<void> initSupabase() async {
  if (_supabaseReady) return;
  await Supabase.initialize(
    url: Config.supabaseUrl,
    publishableKey: Config.supabaseAnonKey,
  );
  _supabaseReady = true;
}

/// Starts the real app on the Login screen with nobody logged in.
Future<void> startApp(WidgetTester tester) async {
  try {
    await Supabase.instance.client.auth.signOut();
  } catch (_) {
    // Not logged in - nothing to do.
  }
  await tester.pumpWidget(
      HasApp(authService: AuthService(), hostelService: HostelService()));
  await waitForKey(tester, 'loginButton', 'the Login screen');
  await pause(tester);
}

/// Defines one test case. Prints `PASS ID` or `FAIL ID: reason`.
void testCase(String id, String title, Future<void> Function(WidgetTester) body) {
  testWidgets('$id $title', (tester) async {
    debugPrint('---- START $id: $title');
    try {
      await body(tester);
      debugPrint('PASS $id');
    } catch (e) {
      final reason = e is TestFailure ? e.message : e.toString();
      debugPrint('FAIL $id: $reason');
      rethrow;
    }
  }, timeout: const Timeout(Duration(minutes: 5)));
}

// ------------------------------------------------------------ waiting

/// Waits a short moment so each step is visible.
Future<void> pause(WidgetTester tester) async {
  await Future<void>.delayed(stepPause);
  await tester.pump();
}

/// Pumps frames until [finder] finds something, or fails with [what].
Future<void> waitFor(WidgetTester tester, Finder finder, String what) async {
  final end = DateTime.now().add(waitTimeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 200));
    if (finder.evaluate().isNotEmpty) return;
  }
  throw TestFailure(
      'Expected $what to be shown, but it did not appear within '
      '${waitTimeout.inSeconds}s');
}

/// Waits for an exact text, e.g. a message or a status.
Future<void> waitForText(WidgetTester tester, String text) =>
    waitFor(tester, find.text(text), '"$text"');

Future<void> waitForKey(WidgetTester tester, String key, String what) =>
    waitFor(tester, find.byKey(Key(key)), what);

/// Waits until [text] is no longer on screen (e.g. a SnackBar closing).
Future<void> waitForGone(WidgetTester tester, String text) async {
  final end = DateTime.now().add(waitTimeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 200));
    if (find.text(text).evaluate().isEmpty) return;
  }
  throw TestFailure('"$text" was still shown after ${waitTimeout.inSeconds}s');
}

/// Fails if [text] is on screen.
void expectNoText(String text, String reason) {
  if (find.text(text).evaluate().isNotEmpty) {
    throw TestFailure('"$text" should not be shown: $reason');
  }
}

/// Fails unless [text] is on screen right now.
void expectText(String text, [String? reason]) {
  if (find.text(text).evaluate().isEmpty) {
    throw TestFailure('Expected "$text" to be shown'
        '${reason == null ? '' : ' ($reason)'}');
  }
}

// ------------------------------------------------------------ actions

/// Pumps frames for [duration] of real time (lets animations finish, such as
/// the keyboard closing or a SnackBar sliding away).
Future<void> pumpFor(WidgetTester tester, Duration duration) async {
  final end = DateTime.now().add(duration);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Closes the on-screen keyboard. On a real device the keyboard shrinks the
/// screen, which can push buttons out of view or under other widgets.
Future<void> hideKeyboard(WidgetTester tester) async {
  final node = FocusManager.instance.primaryFocus;
  final editingText =
      node?.context?.findAncestorWidgetOfExactType<EditableText>() != null;
  final keyboardUp = tester.view.viewInsets.bottom > 0;
  if (!editingText && !keyboardUp) return;
  node?.unfocus();
  await pumpFor(tester, const Duration(milliseconds: 700));
}

/// Waits until no SnackBar is on screen.
Future<void> waitForSnackBarsGone(WidgetTester tester) async {
  final end = DateTime.now().add(waitTimeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 200));
    if (find.byType(SnackBar).evaluate().isEmpty) return;
  }
  throw TestFailure('A SnackBar was still shown after ${waitTimeout.inSeconds}s');
}

/// Hides the keyboard, scrolls [finder] into view and makes sure it can
/// really be tapped (not covered by a SnackBar or the keyboard), then taps.
Future<void> tapOn(WidgetTester tester, Finder finder, String what) async {
  if (finder.evaluate().isEmpty) {
    throw TestFailure('Could not find $what to tap');
  }
  await hideKeyboard(tester);
  await tester.ensureVisible(finder.first);
  await tester.pump();

  if (finder.hitTestable().evaluate().isEmpty) {
    // Something is on top of it: wait for SnackBars to clear and try again.
    await waitForSnackBarsGone(tester);
    await tester.ensureVisible(finder.first);
    await pumpFor(tester, const Duration(milliseconds: 500));
    if (finder.hitTestable().evaluate().isEmpty) {
      throw TestFailure(
          '$what is on screen but covered by another widget, so it cannot be tapped');
    }
  }
  await tester.tap(finder.hitTestable().first);
  await tester.pump();
  await pause(tester);
}

Future<void> tapText(WidgetTester tester, String text) =>
    tapOn(tester, find.text(text), '"$text"');

/// Types [text] into the field with [key].
Future<void> type(WidgetTester tester, String key, String text) async {
  final field = find.byKey(Key(key));
  if (field.evaluate().isEmpty) throw TestFailure('Could not find field $key');
  await tester.ensureVisible(field);
  await tester.pump();
  await tester.enterText(field, text);
  await tester.pump();
  await pause(tester);
}

/// Opens the dropdown with [key] and picks [option].
Future<void> choose(WidgetTester tester, String key, String option) async {
  final dropdown = find.byKey(Key(key));
  if (dropdown.evaluate().isEmpty) throw TestFailure('Could not find $key');
  await tapOn(tester, dropdown, 'the $key dropdown'); // opens the menu

  // The open menu is the last Scrollable on screen.
  final menu = find.byType(Scrollable).last;
  final item = find.descendant(of: menu, matching: find.text(option));
  if (item.evaluate().isEmpty) {
    // Scroll through the menu in case the option is further down.
    try {
      await tester.scrollUntilVisible(item, 100, scrollable: menu);
    } catch (_) {
      final shown = tester
          .widgetList<Text>(find.descendant(of: menu, matching: find.byType(Text)))
          .map((t) => t.data)
          .whereType<String>()
          .toList();
      throw TestFailure('Option "$option" is not in the $key dropdown. '
          'The menu shows: ${shown.join(' | ')}');
    }
  }
  await tapOn(tester, item, 'option "$option"');
  await tester.pumpAndSettle();
}

/// Goes back one screen (app bar back arrow).
Future<void> goBack(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pump();
  await pause(tester);
}

// ------------------------------------------------------------ login

/// Logs in from the Login screen. Does not wait for the result.
Future<void> enterLogin(WidgetTester tester,
    {required String id, required String password, bool admin = false}) async {
  if (admin) await tapText(tester, 'Admin');
  await type(tester, 'loginIdField', id);
  await type(tester, 'passwordField', password);
  await tapOn(tester, find.byKey(const Key('loginButton')), 'the Login button');
}

Future<void> loginStudent(WidgetTester tester, String regNo) async {
  await enterLogin(tester, id: regNo, password: 'Test@1234');
  await waitForText(tester, 'Student Dashboard');
  await pause(tester);
}

Future<void> loginAdmin(WidgetTester tester) async {
  await enterLogin(tester, id: 'admin01', password: 'Admin@1234', admin: true);
  await waitForText(tester, 'Admin Dashboard');
  await pause(tester);
}

// ------------------------------------------------------------ admin

/// From the Admin Dashboard: Applications -> search [regNo] -> open it.
Future<void> openApplication(WidgetTester tester, String regNo) async {
  await tapText(tester, 'Applications');
  await waitForKey(tester, 'searchField', 'the Applications search box');
  await type(tester, 'searchField', regNo);
  // Only the list row, not the search box that also contains the reg no.
  final row = find.descendant(of: find.byType(ListRow), matching: find.text(regNo));
  await waitFor(tester, row, 'the application of $regNo in the list');
  await tapOn(tester, row, 'the application of $regNo');
  await waitForText(tester, 'Application Details');
  await waitForText(tester, 'PERSONAL');
  await pause(tester);
}

/// The status badge in the header of a details screen.
void expectStatus(String status) => expectText(status, 'status badge');

// ------------------------------------------------------------ student form

/// Student details used to fill the Apply for Hostel form
/// (the same values as the student's profile in seed.sql).
class FormData {
  final String fullName, fatherName, gender, cnic, department, semester, cgpa;
  final String guardianContact, homeCity, address;

  const FormData({
    required this.fullName,
    required this.fatherName,
    required this.gender,
    required this.cnic,
    required this.department,
    required this.semester,
    required this.cgpa,
    required this.guardianContact,
    required this.homeCity,
    required this.address,
  });
}

const s1Form = FormData(
  fullName: 'Zeeshan Aslam', fatherName: 'Muhammad Aslam', gender: 'Male',
  cnic: '61101-1234501-1', department: 'BSIT', semester: '4', cgpa: '3.20',
  guardianContact: '03111234501', homeCity: 'Islamabad',
  address: 'House 5, Street 10, G-10/3, Islamabad',
);

const s2Form = FormData(
  fullName: 'Sadia Rehman', fatherName: 'Abdul Rehman', gender: 'Female',
  cnic: '35202-1234502-2', department: 'BSCS', semester: '3', cgpa: '3.45',
  guardianContact: '03111234502', homeCity: 'Lahore',
  address: 'House 18, Block B, Gulberg III, Lahore',
);

const s3Form = FormData(
  fullName: 'Faisal Mustafa', fatherName: 'Ghulam Mustafa', gender: 'Male',
  cnic: '17301-1234503-3', department: 'BSSE', semester: '5', cgpa: '3.10',
  guardianContact: '03111234503', homeCity: 'Peshawar',
  address: 'House 27, Street 4, Hayatabad Phase 3, Peshawar',
);

/// Fills every field of the Apply for Hostel form. Hostel Preference and
/// Contact Number are the test-case inputs; Room Type and Expected stay keep
/// their defaults (Shared, 2).
Future<void> fillApplicationForm(WidgetTester tester, FormData d,
    {required String hostel, required String contact}) async {
  await type(tester, 'fullNameField', d.fullName);
  await type(tester, 'fatherNameField', d.fatherName);
  await choose(tester, 'genderField', d.gender);
  await type(tester, 'cnicField', d.cnic);
  await choose(tester, 'departmentField', d.department);
  await choose(tester, 'semesterField', d.semester);
  await type(tester, 'cgpaField', d.cgpa);
  await choose(tester, 'hostelPreferenceField', hostel);
  await type(tester, 'contactField', contact);
  await type(tester, 'guardianNameField', d.fatherName);
  await type(tester, 'guardianContactField', d.guardianContact);
  await type(tester, 'homeCityField', d.homeCity);
  await type(tester, 'addressField', d.address);
}

/// Taps Submit on the Apply for Hostel form.
Future<void> submitApplication(WidgetTester tester) =>
    tapOn(tester, find.byKey(const Key('submitButton')), 'the Submit button');
