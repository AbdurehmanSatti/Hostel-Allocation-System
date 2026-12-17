import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/application.dart';
import '../../services/hostel_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/messages.dart';
import '../../utils/ui_helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/common.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/grouped_list.dart';
import '../../widgets/metrics_strip.dart';
import '../../widgets/section_header.dart';

/// Occupancy Report (FR-08). Loaded fresh from the database every time the
/// screen opens, so it reflects the latest allocations and cancellations.
class OccupancyReportScreen extends StatefulWidget {
  const OccupancyReportScreen({super.key});

  @override
  State<OccupancyReportScreen> createState() => _OccupancyReportScreenState();
}

class _OccupancyReportScreenState extends State<OccupancyReportScreen> {
  List<HostelOccupancy> _report = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final rooms = await context.read<HostelService>().getRooms();
      if (mounted) setState(() => _report = buildOccupancyReport(rooms));
    } catch (_) {
      if (mounted) showMessage(context, Messages.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  static int _percent(HostelOccupancy h) =>
      h.capacity == 0 ? 0 : (h.occupied * 100 / h.capacity).round();

  @override
  Widget build(BuildContext context) {
    final total = HostelOccupancy(
      'All hostels',
      _report.fold(0, (sum, h) => sum + h.capacity),
      _report.fold(0, (sum, h) => sum + h.occupied),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Occupancy Report'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _loading
          ? const LoadingView()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.page),
                children: [
                  if (_report.isEmpty)
                    const EmptyState(
                      icon: Icons.insert_chart_outlined,
                      message: 'No rooms to report on',
                      hint: 'Add hostels and rooms in the database.',
                    )
                  else ...[
                    const SectionHeader('All hostels'),
                    MetricsStrip(items: [
                      ('${total.capacity}', 'Total Capacity'),
                      ('${total.occupied}', 'Occupied'),
                      ('${total.vacant}', 'Vacant'),
                      ('${_percent(total)}%', 'Occupancy'),
                    ]),
                    const SizedBox(height: AppSpacing.section),
                    const SectionHeader('By hostel'),
                    GroupedSection(
                      dividerIndent: AppSpacing.page,
                      children: [
                        for (final hostel in _report) _HostelRow(hostel),
                      ],
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

/// Hostel name, "occupied / capacity", a thin bar and % on the right.
class _HostelRow extends StatelessWidget {
  final HostelOccupancy data;

  const _HostelRow(this.data);

  @override
  Widget build(BuildContext context) {
    final percent =
        data.capacity == 0 ? 0 : (data.occupied * 100 / data.capacity).round();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, 14, AppSpacing.page, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(hostelLabel(data.hostelName),
                    style: AppText.bodyMedium),
              ),
              Text('$percent%', style: AppText.number),
            ],
          ),
          const SizedBox(height: 10),
          ThinProgressBar(data.capacity == 0 ? 0 : data.occupied / data.capacity),
          const SizedBox(height: 8),
          Text(
            '${data.occupied} / ${data.capacity} occupied  ·  ${data.vacant} vacant',
            style: AppText.secondary.copyWith(
                fontFeatures: AppText.number.fontFeatures),
          ),
        ],
      ),
    );
  }
}
