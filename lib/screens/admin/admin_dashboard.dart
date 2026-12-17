import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/application.dart';
import '../../models/room.dart';
import '../../services/auth_service.dart';
import '../../services/hostel_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/ui_helpers.dart';
import '../../widgets/common.dart';
import '../../widgets/grouped_list.dart';
import '../../widgets/metrics_strip.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_chip.dart';
import '../login/login_screen.dart';
import 'applications_screen.dart';
import 'cancellation_requests_screen.dart';
import 'occupancy_report_screen.dart';
import 'room_availability_screen.dart';

/// Admin Dashboard: exactly 4 tappable options (MANAGE). Logout is in the
/// app bar. The metrics and recent list are information only.
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  List<Application> _applications = [];
  List<Room> _rooms = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final service = context.read<HostelService>();
      final apps = await service.getAllApplications();
      final rooms = await service.getRooms();
      if (!mounted) return;
      setState(() {
        _applications = apps;
        _rooms = rooms;
      });
    } catch (_) {
      // Metrics just show 0 if loading fails.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  int _count(String status) =>
      _applications.where((a) => a.status == status).length;

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    _load(); // numbers may have changed
  }

  Future<void> _logout() async {
    await context.read<AuthService>().signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pending = _count(AppStatus.pending);
    final vacant = _rooms.fold(0, (sum, r) => sum + r.vacant);
    final capacity = _rooms.fold(0, (sum, r) => sum + r.capacity);
    final occupancy =
        capacity == 0 ? 0 : ((capacity - vacant) * 100 / capacity).round();
    final recent = _applications.take(5).toList(); // already newest first

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_outlined),
            onPressed: _logout,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            PageHeader('Dashboard', subtitle: formatLongDate(DateTime.now())),

            // Metrics strip
            if (_loading)
              const SizedBox(height: 84, child: LoadingView())
            else
              MetricsStrip(items: [
                ('${_applications.length}', 'Total applications'),
                ('$pending', 'Pending'),
                ('${_count(AppStatus.allocated)}', 'Allocated'),
                ('$vacant', 'Vacant beds'),
              ]),
            const SizedBox(height: AppSpacing.section),

            // MANAGE: exactly the 4 options
            const SectionHeader('Manage'),
            GroupedSection(dividerIndent: iconRowIndent, children: [
              ListRow(
                icon: Icons.inbox_outlined,
                title: 'Applications',
                subtitle: 'Review, approve and assign beds',
                trailing: RowCount('$pending'),
                onTap: () => _open(const ApplicationsScreen()),
              ),
              ListRow(
                icon: Icons.bed_outlined,
                title: 'Room Availability',
                subtitle: 'Vacant beds by hostel and room',
                trailing: RowCount('$vacant'),
                onTap: () => _open(const RoomAvailabilityScreen()),
              ),
              ListRow(
                icon: Icons.event_busy_outlined,
                title: 'Cancellation Requests',
                subtitle: 'Confirm and release beds',
                trailing: RowCount('${_count(AppStatus.cancellationRequested)}'),
                onTap: () => _open(const CancellationRequestsScreen()),
              ),
              ListRow(
                icon: Icons.insert_chart_outlined,
                title: 'Occupancy Report',
                subtitle: 'Capacity and occupancy per hostel',
                trailing: RowCount('$occupancy%'),
                onTap: () => _open(const OccupancyReportScreen()),
              ),
            ]),
            const SizedBox(height: AppSpacing.section),

            // RECENT APPLICATIONS: information only
            const SectionHeader('Recent applications'),
            if (!_loading && recent.isEmpty)
              GroupedSection(children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  child: Text('No applications yet', style: AppText.secondary),
                ),
              ])
            else if (recent.isNotEmpty)
              GroupedSection(dividerIndent: avatarRowIndent, children: [
                for (final app in recent)
                  ListRow(
                    leading: SquareAvatar(app.displayName),
                    title: app.displayName,
                    subtitle: app.regNo,
                    trailing: BadgeWithNote(
                        status: app.status, note: formatDate(app.createdAt)),
                  ),
              ]),
          ],
        ),
      ),
    );
  }
}
