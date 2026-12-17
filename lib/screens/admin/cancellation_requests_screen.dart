import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/application.dart';
import '../../services/app_exception.dart';
import '../../services/hostel_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/messages.dart';
import '../../utils/ui_helpers.dart';
import '../../widgets/application_sections.dart';
import '../../widgets/common.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/grouped_list.dart';
import '../../widgets/key_value.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_chip.dart';

/// Cancellation Requests (FR-07): allocations whose status is
/// "Cancellation Requested".
class CancellationRequestsScreen extends StatefulWidget {
  const CancellationRequestsScreen({super.key});

  @override
  State<CancellationRequestsScreen> createState() =>
      _CancellationRequestsScreenState();
}

class _CancellationRequestsScreenState
    extends State<CancellationRequestsScreen> {
  List<Application> _requests = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await context.read<HostelService>().getCancellationRequests();
      if (mounted) setState(() => _requests = list);
    } catch (_) {
      if (mounted) showMessage(context, Messages.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openDetails(Application app) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => CancellationDetailsScreen(application: app)));
    _load();
  }

  /// "Hostel C · Room C-104 · Bed 2"
  static String _bedText(Application app) {
    final a = app.allocation;
    if (a == null) return app.hostelPreference;
    return '${a.hostelName}  ·  Room ${a.roomNo}  ·  Bed ${a.bedNo}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cancellation Requests')),
      body: _loading
          ? const LoadingView()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.page),
                children: [
                  if (_requests.isEmpty)
                    const EmptyState(
                      icon: Icons.task_alt_outlined,
                      message: 'No cancellation requests',
                      hint: 'Requests from students will appear here.',
                    )
                  else ...[
                    SectionHeader(_requests.length == 1
                        ? '1 request waiting'
                        : '${_requests.length} requests waiting'),
                    GroupedSection(dividerIndent: avatarRowIndent, children: [
                      for (final app in _requests)
                        ListRow(
                          leading: SquareAvatar(app.displayName),
                          title: app.displayName,
                          subtitle: _bedText(app),
                          subtitleWidget: Text(
                            'Requested ${formatDate(app.cancellationRequestedAt ?? app.createdAt)}',
                            style: AppText.secondary,
                          ),
                          onTap: () => _openDetails(app),
                        ),
                    ]),
                  ],
                ],
              ),
            ),
    );
  }
}

/// Details of one cancellation request with a "Confirm Cancellation" button.
class CancellationDetailsScreen extends StatefulWidget {
  final Application application;

  const CancellationDetailsScreen({super.key, required this.application});

  @override
  State<CancellationDetailsScreen> createState() =>
      _CancellationDetailsScreenState();
}

class _CancellationDetailsScreenState extends State<CancellationDetailsScreen> {
  bool _loading = false;

  Future<void> _confirm() async {
    setState(() => _loading = true);
    try {
      await context
          .read<HostelService>()
          .confirmCancellation(widget.application.id);
      if (!mounted) return;
      showMessage(context, Messages.cancellationConfirmed);
      Navigator.of(context).pop();
    } on AppException catch (e) {
      if (mounted) showMessage(context, e.message);
    } catch (_) {
      if (mounted) showMessage(context, Messages.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.application;
    final allocation = app.allocation;
    return Scaffold(
      appBar: AppBar(title: const Text('Cancellation Details')),
      bottomNavigationBar: app.status == AppStatus.cancellationRequested
          ? BottomActionBar(children: [
              FilledButton(
                onPressed: _loading ? null : _confirm,
                style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
                child: _loading
                    ? const ButtonSpinner()
                    : const Text('Confirm Cancellation'),
              ),
            ])
          : null,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.section),
            child: Row(
              children: [
                SquareAvatar(app.displayName, size: 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(app.displayName,
                          style: AppText.pageTitle.copyWith(fontSize: 19)),
                      const SizedBox(height: 2),
                      Text(app.regNo, style: AppText.secondary),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusChip(app.status),
              ],
            ),
          ),
          DetailSection(title: 'Bed to release', rows: [
            if (allocation != null) ...[
              InfoRow('Hostel', allocation.hostelName),
              InfoRow('Room', allocation.roomNo),
              InfoRow('Bed', allocation.bedNo.toString()),
            ],
            InfoRow('Requested on',
                formatDate(app.cancellationRequestedAt ?? app.createdAt)),
          ]),
          ApplicationSections(app),
        ],
      ),
    );
  }
}
