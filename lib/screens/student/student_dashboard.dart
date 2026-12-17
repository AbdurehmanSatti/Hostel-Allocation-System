import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/application.dart';
import '../../models/student.dart';
import '../../services/auth_service.dart';
import '../../services/hostel_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/ui_helpers.dart';
import '../../widgets/grouped_list.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_chip.dart';
import '../login/login_screen.dart';
import 'apply_screen.dart';
import 'my_application_screen.dart';

/// Student Dashboard: exactly 3 tappable options (ACTIONS), nothing
/// admin-related. The greeting, application status and notices are
/// information only.
class StudentDashboard extends StatefulWidget {
  final Student student;

  const StudentDashboard({super.key, required this.student});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  Application? _application;
  bool _loading = true;

  static const _notices = [
    ('28 Nov', 'Mess timings: breakfast 7:00-9:00, lunch 12:30-2:30, dinner 7:30-9:30.'),
    ('24 Nov', 'Hostel gates close at 10:30 PM. Late entry needs warden approval.'),
    ('18 Nov', 'Hostel fee for the new semester is due within 7 days of allocation.'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final app = await context
          .read<HostelService>()
          .getLatestApplication(widget.student.id);
      if (mounted) setState(() => _application = app);
    } catch (_) {
      // The status row simply shows "Not applied".
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    _load(); // status may have changed
  }

  Future<void> _logout() async {
    await context.read<AuthService>().signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  /// Short "what happens next" line for the status row.
  String _nextStep(Application? app) {
    if (app == null) return 'You have not applied yet. Use Apply for Hostel to start.';
    final a = app.allocation;
    switch (app.status) {
      case AppStatus.pending:
        return 'Your application is waiting for review by the hostel office.';
      case AppStatus.approved:
        return 'You are approved. A bed will be assigned to you soon.';
      case AppStatus.allocated:
        return a == null
            ? 'A bed has been assigned to you.'
            : 'Your bed: ${a.hostelName}, Room ${a.roomNo}, Bed ${a.bedNo}.';
      case AppStatus.rejected:
        return 'Your application was not accepted. You can apply again.';
      case AppStatus.cancellationRequested:
        return 'Your cancellation request is waiting for admin confirmation.';
      default:
        return 'Your allocation was cancelled. You can apply again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.student;
    final firstName = s.displayName.split(' ').first;
    final details = [
      ?s.regNo,
      ?s.department,
      if (s.semester != null) 'Semester ${s.semester}',
    ].join('  ·  ');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Dashboard'),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            PageHeader('${greetingFor(DateTime.now())}, $firstName',
                subtitle: details),

            // APPLICATION: current status + next step
            const SectionHeader('Application'),
            GroupedSection(children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.page),
                child: _loading
                    ? Text('Loading status…', style: AppText.secondary)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StatusChip(_application?.status ?? 'Not applied'),
                          const SizedBox(height: 8),
                          Text(_nextStep(_application), style: AppText.body),
                        ],
                      ),
              ),
            ]),
            const SizedBox(height: AppSpacing.section),

            // ACTIONS: exactly the 3 options
            const SectionHeader('Actions'),
            GroupedSection(dividerIndent: iconRowIndent, children: [
              ListRow(
                icon: Icons.edit_note_outlined,
                title: 'Apply for Hostel',
                subtitle: 'Submit a new hostel application',
                onTap: () => _open(ApplyScreen(student: s)),
              ),
              ListRow(
                icon: Icons.description_outlined,
                title: 'My Application',
                subtitle: 'Status, room and submitted details',
                onTap: () => _open(MyApplicationScreen(student: s)),
              ),
              ListRow(
                icon: Icons.logout_outlined,
                title: 'Logout',
                titleColor: AppColors.accent,
                showChevron: false,
                onTap: _logout,
              ),
            ]),
            const SizedBox(height: AppSpacing.section),

            // NOTICES: information only
            const SectionHeader('Notices'),
            GroupedSection(dividerIndent: AppSpacing.page, children: [
              for (final (date, text) in _notices)
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.page, vertical: AppSpacing.row),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 56,
                        child: Text(date,
                            style: AppText.secondary.copyWith(height: 1.55)),
                      ),
                      Expanded(child: Text(text, style: AppText.body)),
                    ],
                  ),
                ),
            ]),
          ],
        ),
      ),
    );
  }
}
