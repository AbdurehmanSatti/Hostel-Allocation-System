import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/application.dart';
import '../../models/room.dart';
import '../../services/app_exception.dart';
import '../../services/hostel_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/messages.dart';
import '../../utils/ui_helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/application_sections.dart';
import '../../widgets/common.dart';
import '../../widgets/grouped_list.dart';
import '../../widgets/key_value.dart';
import '../../widgets/status_chip.dart';

/// Application Details: approve / reject (FR-05) and assign a bed (FR-06).
/// Actions are pinned in a bar at the bottom.
class ApplicationDetailsScreen extends StatefulWidget {
  final int applicationId;

  const ApplicationDetailsScreen({super.key, required this.applicationId});

  @override
  State<ApplicationDetailsScreen> createState() =>
      _ApplicationDetailsScreenState();
}

class _ApplicationDetailsScreenState extends State<ApplicationDetailsScreen> {
  Application? _application;
  List<Room> _rooms = [];
  int? _selectedRoomId;
  bool _loading = true;

  HostelService get _service => context.read<HostelService>();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final app = await _service.getApplication(widget.applicationId);
      final rooms = await _service.getRooms();
      if (!mounted) return;
      setState(() {
        _application = app;
        _rooms = rooms;
      });
    } catch (_) {
      if (mounted) showMessage(context, Messages.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Runs [action], shows [successMessage] or the error, then reloads.
  Future<void> _run(Future<void> Function() action, String successMessage) async {
    setState(() => _loading = true);
    try {
      await action();
      if (mounted) showMessage(context, successMessage);
    } on AppException catch (e) {
      if (mounted) showMessage(context, e.message);
    } catch (_) {
      if (mounted) showMessage(context, Messages.somethingWentWrong);
    }
    await _load();
  }

  void _approve() {
    _run(() => _service.approveApplication(_application!.id),
        Messages.applicationApproved);
  }

  Future<void> _reject() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const RejectDialog(),
    );
    if (reason == null) return; // dialog cancelled, status stays Pending
    _run(() => _service.rejectApplication(_application!.id, reason),
        Messages.applicationRejected);
  }

  void _assignBed() {
    if (_selectedRoomId == null) {
      showMessage(context, Messages.selectRoom);
      return;
    }
    final room = _rooms.firstWhere((r) => r.id == _selectedRoomId);
    final error = checkCanAssignBed(_application!.status, room);
    if (error != null) {
      showMessage(context, error); // nothing changes
      return;
    }
    _run(() => _service.assignBed(_application!.id, room.id),
        Messages.bedAssigned);
  }

  @override
  Widget build(BuildContext context) {
    final app = _application;
    return Scaffold(
      appBar: AppBar(title: const Text('Application Details')),
      bottomNavigationBar:
          (_loading || app == null) ? null : _buildActions(app),
      body: _loading
          ? const LoadingView()
          : app == null
              ? Center(
                  child: Text(Messages.somethingWentWrong,
                      style: AppText.secondary))
              : RefreshIndicator(onRefresh: _load, child: _buildBody(app)),
    );
  }

  /// Bottom bar: Approve / Reject for Pending; room + Assign Bed while the
  /// application has no bed (only Approved passes the check in _assignBed).
  Widget? _buildActions(Application app) {
    final isPending = app.status == AppStatus.pending;
    final noBed = app.allocation == null;
    if (!isPending && !noBed) return null;

    const buttonPadding = EdgeInsets.symmetric(horizontal: 12);
    final assignButton = app.status == AppStatus.approved
        ? FilledButton(
            onPressed: _assignBed,
            style: FilledButton.styleFrom(padding: buttonPadding),
            child: const Text('Assign Bed', maxLines: 1))
        : OutlinedButton(
            onPressed: _assignBed,
            style: OutlinedButton.styleFrom(padding: buttonPadding),
            child: const Text('Assign Bed', maxLines: 1));

    return BottomActionBar(children: [
      if (isPending)
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: _approve,
                child: const Text('Approve'),
              ),
            ),
            const SizedBox(width: AppSpacing.row),
            Expanded(
              child: OutlinedButton(
                onPressed: _reject,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.accent,
                  side: const BorderSide(color: AppColors.accent),
                ),
                child: const Text('Reject'),
              ),
            ),
          ],
        ),
      if (noBed)
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                key: const Key('roomDropdown'),
                initialValue: _selectedRoomId,
                isExpanded: true,
                style: AppText.body,
                dropdownColor: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radius),
                icon: const Icon(Icons.expand_more, color: AppColors.textMuted),
                hint: Text('Select room',
                    style: AppText.body.copyWith(color: AppColors.textMuted)),
                decoration: const InputDecoration(
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 11)),
                selectedItemBuilder: (_) => [
                  for (final room in _rooms)
                    Text(
                      '${room.roomNo}  ·  ${room.isFull ? 'Full' : '${room.vacant} vacant'}',
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
                items: [
                  for (final room in _rooms)
                    DropdownMenuItem(
                      value: room.id,
                      child: Text(room.label, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (value) => setState(() => _selectedRoomId = value),
              ),
            ),
            const SizedBox(width: AppSpacing.row),
            SizedBox(width: 132, child: assignButton),
          ],
        ),
    ]);
  }

  Widget _buildBody(Application app) {
    final allocation = app.allocation;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        // Header: initials, name, reg no, status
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(app.displayName,
                              style: AppText.pageTitle.copyWith(fontSize: 19)),
                        ),
                        const SizedBox(width: 8),
                        StatusChip(app.status),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                        '${app.regNo}  ·  Applied ${formatDate(app.createdAt)}',
                        style: AppText.secondary),
                  ],
                ),
              ),
            ],
          ),
        ),

        if (app.status == AppStatus.rejected)
          DetailSection(title: 'Rejection', rows: [
            InfoRow('Rejection Reason', app.rejectionReason ?? '',
                valueColor: AppColors.rejectedFg),
          ]),

        if (allocation != null)
          DetailSection(title: 'Allocation', rows: [
            InfoRow('Hostel', allocation.hostelName),
            InfoRow('Room', allocation.roomNo),
            InfoRow('Bed', allocation.bedNo.toString()),
          ]),

        ApplicationSections(app),
      ],
    );
  }
}

/// Dialog asking for the rejection reason. Returns the reason, or null if
/// the admin cancels.
class RejectDialog extends StatefulWidget {
  const RejectDialog({super.key});

  @override
  State<RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<RejectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reject Application'),
      content: Form(
        key: _formKey,
        child: LabeledField(
          label: 'Rejection Reason',
          child: TextFormField(
            key: const Key('rejectionReasonField'),
            controller: _reasonController,
            maxLines: 3,
            style: AppText.body,
            decoration: const InputDecoration(
                hintText: 'Shown to the student on My Application'),
            validator: validateRejectionReason,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(88, 40),
            backgroundColor: AppColors.accent,
          ),
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(context, _reasonController.text.trim());
          },
          child: const Text('Reject'),
        ),
      ],
    );
  }
}
