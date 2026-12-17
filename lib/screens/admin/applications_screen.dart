import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/application.dart';
import '../../services/hostel_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/messages.dart';
import '../../utils/ui_helpers.dart';
import '../../widgets/common.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/grouped_list.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_chip.dart';
import 'application_details_screen.dart';

/// Lists all applications (FR-05) with a search box and status tabs.
class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  List<Application> _applications = [];
  bool _loading = true;
  String? _statusFilter; // null = All
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await context.read<HostelService>().getAllApplications();
      if (mounted) setState(() => _applications = list);
    } catch (_) {
      if (mounted) showMessage(context, Messages.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Applications matching the selected status and the search text.
  List<Application> get _filtered {
    final query = _search.trim().toLowerCase();
    return _applications.where((a) {
      if (_statusFilter != null && a.status != _statusFilter) return false;
      if (query.isEmpty) return true;
      return a.displayName.toLowerCase().contains(query) ||
          a.regNo.toLowerCase().contains(query);
    }).toList();
  }

  int _count(String? status) => status == null
      ? _applications.length
      : _applications.where((a) => a.status == status).length;

  Future<void> _openDetails(Application app) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ApplicationDetailsScreen(applicationId: app.id)));
    _load(); // refresh after changes
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    return Scaffold(
      appBar: AppBar(title: const Text('Applications')),
      body: Column(
        children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, AppSpacing.row, AppSpacing.page, 4),
            child: TextField(
              key: const Key('searchField'),
              style: AppText.body,
              decoration: const InputDecoration(
                hintText: 'Search by name or reg no',
                prefixIcon: Icon(Icons.search, size: 20),
              ),
              onChanged: (value) => setState(() => _search = value),
            ),
          ),
          UnderlineTabs<String?>(
            tabs: [
              (null, 'All', _count(null)),
              for (final status in AppStatus.all) (status, status, _count(status)),
            ],
            selected: _statusFilter,
            onChanged: (status) => setState(() => _statusFilter = status),
          ),
          Expanded(
            child: _loading
                ? const LoadingView()
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSpacing.page),
                      children: [
                        if (list.isEmpty)
                          const EmptyState(
                            icon: Icons.search_off_outlined,
                            message: 'No applications found',
                            hint: 'Try another status or search term.',
                          )
                        else ...[
                          SectionHeader(list.length == 1
                              ? '1 application'
                              : '${list.length} applications'),
                          GroupedSection(dividerIndent: avatarRowIndent, children: [
                            for (final app in list)
                              ListRow(
                                leading: SquareAvatar(app.displayName),
                                title: app.displayName,
                                subtitle: app.regNo,
                                trailing: BadgeWithNote(
                                    status: app.status, note: app.department),
                                showChevron: false,
                                onTap: () => _openDetails(app),
                              ),
                          ]),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
