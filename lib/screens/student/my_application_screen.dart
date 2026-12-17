import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/application.dart';
import '../../models/student.dart';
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
import '../../widgets/status_timeline.dart';

/// My Application: the student's latest application with a status timeline.
class MyApplicationScreen extends StatefulWidget {
  final Student student;

  const MyApplicationScreen({super.key, required this.student});

  @override
  State<MyApplicationScreen> createState() => _MyApplicationScreenState();
}

class _MyApplicationScreenState extends State<MyApplicationScreen> {
  Application? _application;
  bool _loading = true;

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
      if (mounted) showMessage(context, Messages.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _requestCancellation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Request Cancellation'),
        content: const Text(
            'Your bed stays reserved until the hostel office confirms the '
            'cancellation. Do you want to continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(88, 40),
              backgroundColor: AppColors.accent,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _loading = true);
    try {
      await context.read<HostelService>().requestCancellation(_application!.id);
      if (mounted) showMessage(context, Messages.cancellationRequested);
    } catch (_) {
      if (mounted) showMessage(context, Messages.somethingWentWrong);
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final app = _application;
    return Scaffold(
      appBar: AppBar(title: const Text('My Application')),
      bottomNavigationBar: !_loading && app?.status == AppStatus.allocated
          ? BottomActionBar(children: [
              OutlinedButton(
                onPressed: _requestCancellation,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.accent,
                  side: const BorderSide(color: AppColors.accent),
                ),
                child: const Text('Request Cancellation'),
              ),
            ])
          : null,
      body: _loading
          ? const LoadingView()
          : RefreshIndicator(
              onRefresh: _load,
              child: app == null
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSpacing.page),
                      children: const [
                        EmptyState(
                          icon: Icons.description_outlined,
                          message: Messages.noApplication,
                          hint: 'Use Apply for Hostel on the dashboard to start.',
                        ),
                      ],
                    )
                  : _buildDetails(app),
            ),
    );
  }

  Widget _buildDetails(Application app) {
    final allocation = app.allocation;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        // Header row with the status badge
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, AppSpacing.section),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hostelLabel(app.hostelPreference),
                        style: AppText.pageTitle),
                    const SizedBox(height: 4),
                    Text('Application #${app.id}  ·  ${formatDate(app.createdAt)}',
                        style: AppText.secondary.copyWith(fontSize: 14)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: StatusChip(app.status),
              ),
            ],
          ),
        ),

        // Rejected: reason, clearly marked
        if (app.status == AppStatus.rejected) ...[
          Container(
            padding: const EdgeInsets.all(AppSpacing.page),
            decoration: BoxDecoration(
              color: AppColors.rejectedBg,
              borderRadius: BorderRadius.circular(AppSpacing.radius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('REJECTION REASON',
                    style: AppText.sectionLabel
                        .copyWith(color: AppColors.rejectedFg)),
                const SizedBox(height: 6),
                Text(app.rejectionReason ?? '',
                    style: AppText.bodyMedium
                        .copyWith(color: AppColors.rejectedFg)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.section),
        ],

        // Allocated / Cancellation Requested: the bed
        if (allocation != null)
          DetailSection(title: 'Your room', rows: [
            InfoRow('Hostel', allocation.hostelName),
            InfoRow('Room', allocation.roomNo),
            InfoRow('Bed', allocation.bedNo.toString()),
          ]),

        // Timeline
        const SectionHeader('Progress'),
        GroupedSection(children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: StatusTimeline(steps: buildTimelineSteps(app)),
          ),
        ]),
        const SizedBox(height: AppSpacing.section),

        ApplicationSections(app),
      ],
    );
  }
}
