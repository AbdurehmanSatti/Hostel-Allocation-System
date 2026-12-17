// Renders every main screen with sample data on a phone-sized screen.
// Fails if a screen throws or has a layout overflow.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_allocation/models/application.dart';
import 'package:hostel_allocation/screens/admin/admin_dashboard.dart';
import 'package:hostel_allocation/screens/admin/application_details_screen.dart';
import 'package:hostel_allocation/screens/admin/applications_screen.dart';
import 'package:hostel_allocation/screens/admin/cancellation_requests_screen.dart';
import 'package:hostel_allocation/screens/admin/occupancy_report_screen.dart';
import 'package:hostel_allocation/screens/admin/room_availability_screen.dart';
import 'package:hostel_allocation/screens/student/my_application_screen.dart';
import 'package:hostel_allocation/screens/student/student_dashboard.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/mocks.dart';
import 'helpers/sample_data.dart';

void main() {
  late MockAuthService auth;
  late MockHostelService hostel;

  setUp(() {
    auth = MockAuthService();
    hostel = MockHostelService();
    stubSampleData(hostel);
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 2400); // phone, 432 x 960 dp
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrapWithServices(screen, auth: auth, hostel: hostel));
    await tester.pumpAndSettle();
  }

  testWidgets('Admin Dashboard shows metrics, 4 options and recent list',
      (tester) async {
    await pumpScreen(tester, const AdminDashboard());
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Total applications'), findsOneWidget);
    expect(find.text('Vacant beds'), findsOneWidget);
    expect(find.text('RECENT APPLICATIONS'), findsOneWidget);
    for (final option in [
      'Applications', 'Room Availability', 'Cancellation Requests', 'Occupancy Report',
    ]) {
      expect(find.text(option), findsOneWidget, reason: option);
    }
  });

  testWidgets('Applications list filters by status tab and search', (tester) async {
    await pumpScreen(tester, const ApplicationsScreen());
    expect(find.text('13 APPLICATIONS'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab_Pending')));
    await tester.pumpAndSettle();
    expect(find.text('4 APPLICATIONS'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab_All')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('searchField')), '01-135232-104');
    await tester.pumpAndSettle();
    expect(find.text('1 APPLICATION'), findsOneWidget);
    expect(find.text('Rimsha Nazir'), findsOneWidget);
  });

  for (final status in AppStatus.all) {
    testWidgets('Application Details renders for $status', (tester) async {
      final app = sampleWithStatus(status);
      when(() => hostel.getApplication(app.id)).thenAnswer((_) async => app);
      await pumpScreen(tester, ApplicationDetailsScreen(applicationId: app.id));
      expect(find.text('PERSONAL'), findsOneWidget);
      if (status == AppStatus.pending) {
        expect(find.text('Approve'), findsOneWidget);
        expect(find.text('Reject'), findsOneWidget);
      }
      if (app.allocation == null) expect(find.text('Assign Bed'), findsOneWidget);
    });

    testWidgets('My Application renders for $status', (tester) async {
      final app = sampleWithStatus(status);
      when(() => hostel.getLatestApplication(any())).thenAnswer((_) async => app);
      await pumpScreen(tester, MyApplicationScreen(student: testStudent));
      expect(find.text(status), findsWidgets);
      expect(find.text('Request Cancellation'),
          status == AppStatus.allocated ? findsOneWidget : findsNothing);
    });

    testWidgets('Student Dashboard renders for $status', (tester) async {
      final app = sampleWithStatus(status);
      when(() => hostel.getLatestApplication(any())).thenAnswer((_) async => app);
      await pumpScreen(tester, StudentDashboard(student: testStudent));
      expect(find.text('APPLICATION'), findsOneWidget);
      expect(find.text(status), findsOneWidget);
    });
  }

  testWidgets('My Application empty state', (tester) async {
    when(() => hostel.getLatestApplication(any())).thenAnswer((_) async => null);
    await pumpScreen(tester, MyApplicationScreen(student: testStudent));
    expect(find.text('You have not applied for a hostel yet'), findsOneWidget);
  });

  testWidgets('Room Availability shows Full label and vacancy text',
      (tester) async {
    await pumpScreen(tester, const RoomAvailabilityScreen());
    expect(find.text('Full'), findsOneWidget); // A-102
    expect(find.text('2 of 3 vacant'), findsOneWidget); // A-101
    expect(find.text('Hostel C (Boys)'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab_Hostel C (Boys)')));
    await tester.pumpAndSettle();
    expect(find.text('7 ROOMS'), findsOneWidget);
    expect(find.text('Full'), findsNWidgets(2)); // C-101, C-104
  });

  testWidgets('Occupancy Report shows totals and per-hostel rows',
      (tester) async {
    await pumpScreen(tester, const OccupancyReportScreen());
    expect(find.text('Total Capacity'), findsOneWidget);
    expect(find.text('49'), findsOneWidget); // 5 + 4 + 20 + 20
    expect(find.text('60%'), findsOneWidget); // Hostel A: 3 of 5
    expect(find.text('3 / 5 occupied  ·  2 vacant'), findsOneWidget);
    expect(find.text('0 / 4 occupied  ·  4 vacant'), findsOneWidget);
  });

  testWidgets('Cancellation Requests list', (tester) async {
    await pumpScreen(tester, const CancellationRequestsScreen());
    expect(find.text('2 REQUESTS WAITING'), findsOneWidget);
    expect(find.text('Hostel C  ·  Room C-104  ·  Bed 2'), findsOneWidget);
    expect(find.text('Requested 26 Nov 2026'), findsOneWidget);
  });

  testWidgets('Cancellation Requests empty state', (tester) async {
    when(() => hostel.getCancellationRequests()).thenAnswer((_) async => []);
    await pumpScreen(tester, const CancellationRequestsScreen());
    expect(find.text('No cancellation requests'), findsOneWidget);
  });
}
