// FR-01 Login: validation and error messages (no network, services mocked).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_allocation/main.dart';
import 'package:hostel_allocation/models/student.dart';
import 'package:hostel_allocation/services/app_exception.dart';
import 'package:hostel_allocation/utils/messages.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/mocks.dart';

void main() {
  late MockAuthService auth;
  late MockHostelService hostel;

  setUp(() {
    auth = MockAuthService();
    hostel = MockHostelService();
    // Data the dashboards load after login.
    when(() => hostel.getLatestApplication(any())).thenAnswer((_) async => null);
    when(() => hostel.getAllApplications()).thenAnswer((_) async => []);
    when(() => hostel.getRooms()).thenAnswer((_) async => []);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    // Tall phone-like screen so every dashboard option is built.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(HasApp(
        authService: auth, hostelService: hostel));
  }

  void verifySignInNeverCalled() {
    verifyNever(() => auth.signIn(
          loginId: any(named: 'loginId'),
          password: any(named: 'password'),
          asAdmin: any(named: 'asAdmin'),
        ));
  }

  testWidgets('login screen shows title and Student / Admin options',
      (tester) async {
    await pumpApp(tester);

    expect(find.text('Hostel Allocation System'), findsOneWidget);
    expect(find.text('Student'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('Registration Number'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('Admin option shows Username field', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();

    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Registration Number'), findsNothing);
  });

  testWidgets('empty fields show "This field is required" and do not call Supabase',
      (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pump();

    expect(find.text('This field is required'), findsNWidgets(2));
    verifySignInNeverCalled();
  });

  testWidgets('empty password only shows one error', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('loginIdField')), '01-135232-101');
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pump();

    expect(find.text(Messages.fieldRequired), findsOneWidget);
    verifySignInNeverCalled();
  });

  testWidgets('wrong student credentials show the student error',
      (tester) async {
    when(() => auth.signIn(
          loginId: any(named: 'loginId'),
          password: any(named: 'password'),
          asAdmin: false,
        )).thenThrow(AppException(Messages.invalidStudent));

    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('loginIdField')), '01-135232-101');
    await tester.enterText(find.byKey(const Key('passwordField')), 'wrong');
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pump();

    expect(find.text('Invalid registration number or password'), findsOneWidget);
  });

  testWidgets('student account on the Admin option shows "Invalid admin credentials"',
      (tester) async {
    when(() => auth.signIn(
          loginId: any(named: 'loginId'),
          password: any(named: 'password'),
          asAdmin: true,
        )).thenThrow(AppException(Messages.invalidAdmin));

    await pumpApp(tester);
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('loginIdField')), '01-135232-101');
    await tester.enterText(find.byKey(const Key('passwordField')), 'Test@1234');
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pump();

    expect(find.text('Invalid admin credentials'), findsOneWidget);
    verify(() => auth.signIn(
        loginId: '01-135232-101', password: 'Test@1234', asAdmin: true)).called(1);
  });

  testWidgets('student login opens Student Dashboard with exactly 3 options',
      (tester) async {
    when(() => auth.signIn(
          loginId: any(named: 'loginId'),
          password: any(named: 'password'),
          asAdmin: false,
        )).thenAnswer((_) async => testStudent);

    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('loginIdField')), '01-135232-101');
    await tester.enterText(find.byKey(const Key('passwordField')), 'Test@1234');
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();

    expect(find.text('Student Dashboard'), findsOneWidget);
    expect(find.text('Apply for Hostel'), findsOneWidget);
    expect(find.text('My Application'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);
    expect(find.text('Applications'), findsNothing);
    expect(find.text('Occupancy Report'), findsNothing);
  });

  testWidgets('admin login opens Admin Dashboard with 4 options',
      (tester) async {
    when(() => auth.signIn(
          loginId: any(named: 'loginId'),
          password: any(named: 'password'),
          asAdmin: true,
        )).thenAnswer((_) async =>
        Student(id: 'admin-id', role: 'admin', username: 'admin01'));

    await pumpApp(tester);
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('loginIdField')), 'admin01');
    await tester.enterText(find.byKey(const Key('passwordField')), 'Admin@1234');
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();

    expect(find.text('Admin Dashboard'), findsOneWidget);
    expect(find.text('Applications'), findsOneWidget);
    expect(find.text('Room Availability'), findsOneWidget);
    expect(find.text('Cancellation Requests'), findsOneWidget);
    expect(find.text('Occupancy Report'), findsOneWidget);
  });
}
