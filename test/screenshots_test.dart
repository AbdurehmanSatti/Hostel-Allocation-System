// Renders every screen at 390 x 844 (a typical phone) with the sample data and
// saves a PNG of each to test/screenshots/. Fonts are loaded for real
// (bundled IBM Plex Sans + Material Icons) so the images look like the app.
//
//   flutter test test/screenshots_test.dart
//
// The PNGs are regenerated on every run; open them to review the design.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_allocation/main.dart';
import 'package:hostel_allocation/models/application.dart';
import 'package:hostel_allocation/screens/admin/admin_dashboard.dart';
import 'package:hostel_allocation/screens/admin/application_details_screen.dart';
import 'package:hostel_allocation/screens/admin/applications_screen.dart';
import 'package:hostel_allocation/screens/admin/cancellation_requests_screen.dart';
import 'package:hostel_allocation/screens/admin/occupancy_report_screen.dart';
import 'package:hostel_allocation/screens/admin/room_availability_screen.dart';
import 'package:hostel_allocation/screens/student/apply_screen.dart';
import 'package:hostel_allocation/screens/student/my_application_screen.dart';
import 'package:hostel_allocation/screens/student/student_dashboard.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/mocks.dart';
import 'helpers/sample_data.dart';

const _outDir = 'test/screenshots';
const _boundaryKey = Key('screenshotBoundary');

Future<ByteData> _fontBytes(String path) async =>
    ByteData.sublistView(await File(path).readAsBytes());

/// Finds MaterialIcons-Regular.otf in the Flutter SDK that runs the tests.
String _materialIconsPath() {
  final root = Platform.environment['FLUTTER_ROOT'] ??
      // .../flutter/bin/cache/artifacts/engine/<platform>/flutter_tester
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.parent.path;
  return '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
}

Future<void> _loadFonts() async {
  final plex = FontLoader('IBMPlexSans');
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    plex.addFont(_fontBytes('assets/fonts/IBMPlexSans-$weight.ttf'));
  }
  await plex.load();

  final icons = FontLoader('MaterialIcons')
    ..addFont(_fontBytes(_materialIconsPath()));
  await icons.load();
}

void main() {
  late MockAuthService auth;
  late MockHostelService hostel;

  setUpAll(() async {
    await _loadFonts();
    Directory(_outDir).createSync(recursive: true);
  });

  setUp(() {
    auth = MockAuthService();
    hostel = MockHostelService();
    stubSampleData(hostel);
    when(() => hostel.getLatestApplication(any())).thenAnswer(
        (_) async => sampleWithStatus(AppStatus.pending));
  });

  /// Shows [screen] in a 390 x 844 phone frame.
  Future<void> show(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // Clear the previous screen so state (and its loaded data) starts fresh.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(RepaintBoundary(
      key: _boundaryKey,
      child: wrapWithServices(screen, auth: auth, hostel: hostel),
    ));
    await tester.pumpAndSettle();
  }

  /// Saves the current frame as test/screenshots/<name>.png.
  Future<void> capture(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    final boundary =
        tester.renderObject<RenderRepaintBoundary>(find.byKey(_boundaryKey));
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_outDir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      image.dispose();
    });
  }

  // ------------------------------------------------------------- login

  testWidgets('01 login', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(RepaintBoundary(
      key: _boundaryKey,
      child: HasApp(authService: auth, hostelService: hostel),
    ));
    await tester.pumpAndSettle();
    await capture(tester, '01_login_student');

    await tester.tap(find.text('Admin'));
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();
    await capture(tester, '02_login_admin_errors');
  });

  // ----------------------------------------------------------- student

  testWidgets('03 student dashboard', (tester) async {
    await show(tester, StudentDashboard(student: testStudent));
    await capture(tester, '03_student_dashboard');
  });

  testWidgets('04 apply form', (tester) async {
    await show(tester, ApplyScreen(student: testStudent));
    await capture(tester, '04_apply_form');

    await tester.tap(find.byKey(const Key('submitButton')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -700));
    await capture(tester, '05_apply_form_errors');
  });

  testWidgets('06 my application', (tester) async {
    when(() => hostel.getLatestApplication(any()))
        .thenAnswer((_) async => sampleWithStatus(AppStatus.allocated));
    await show(tester, MyApplicationScreen(student: testStudent));
    await capture(tester, '06_my_application_allocated');

    when(() => hostel.getLatestApplication(any()))
        .thenAnswer((_) async => sampleWithStatus(AppStatus.rejected));
    await show(tester, MyApplicationScreen(student: testStudent));
    await capture(tester, '07_my_application_rejected');

    when(() => hostel.getLatestApplication(any())).thenAnswer((_) async => null);
    await show(tester, MyApplicationScreen(student: testStudent));
    await capture(tester, '08_my_application_empty');
  });

  // ------------------------------------------------------------- admin

  testWidgets('09 admin dashboard', (tester) async {
    await show(tester, const AdminDashboard());
    await capture(tester, '09_admin_dashboard');
  });

  testWidgets('10 applications', (tester) async {
    await show(tester, const ApplicationsScreen());
    await capture(tester, '10_applications');
  });

  testWidgets('11 application details', (tester) async {
    for (final (status, name) in [
      (AppStatus.pending, '11_application_details_pending'),
      (AppStatus.approved, '12_application_details_approved'),
    ]) {
      final app = sampleWithStatus(status);
      when(() => hostel.getApplication(app.id)).thenAnswer((_) async => app);
      await show(tester, ApplicationDetailsScreen(applicationId: app.id));
      await capture(tester, name);
    }

    // Reject dialog with the empty-reason error
    await tester.pumpWidget(const SizedBox());
    final pending = sampleWithStatus(AppStatus.pending);
    when(() => hostel.getApplication(pending.id)).thenAnswer((_) async => pending);
    await show(tester, ApplicationDetailsScreen(applicationId: pending.id));
    await tester.tap(find.text('Reject'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reject'));
    await capture(tester, '13_reject_dialog');
  });

  testWidgets('14 room availability', (tester) async {
    await show(tester, const RoomAvailabilityScreen());
    await tester.tap(find.byKey(const Key('tab_Hostel C (Boys)')));
    await capture(tester, '14_room_availability');
  });

  testWidgets('15 occupancy report', (tester) async {
    await show(tester, const OccupancyReportScreen());
    await capture(tester, '15_occupancy_report');
  });

  testWidgets('16 cancellation requests', (tester) async {
    await show(tester, const CancellationRequestsScreen());
    await capture(tester, '16_cancellation_requests');

    await show(tester, CancellationDetailsScreen(
        application: sampleWithStatus(AppStatus.cancellationRequested)));
    await capture(tester, '17_cancellation_details');

    when(() => hostel.getCancellationRequests()).thenAnswer((_) async => []);
    await show(tester, const CancellationRequestsScreen());
    await capture(tester, '18_cancellation_requests_empty');
  });
}
