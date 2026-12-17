import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/application.dart';
import '../../models/room.dart';
import '../../services/hostel_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/messages.dart';
import '../../utils/ui_helpers.dart';
import '../../widgets/common.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/grouped_list.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_chip.dart';

/// Room Availability (FR-04): rooms of the selected hostel with
/// capacity, occupied and vacant counts.
class RoomAvailabilityScreen extends StatefulWidget {
  const RoomAvailabilityScreen({super.key});

  @override
  State<RoomAvailabilityScreen> createState() => _RoomAvailabilityScreenState();
}

class _RoomAvailabilityScreenState extends State<RoomAvailabilityScreen> {
  String _hostel = hostelNames.first;
  List<Room> _rooms = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final rooms =
          await context.read<HostelService>().getRooms(hostelName: _hostel);
      if (mounted) setState(() => _rooms = rooms);
    } catch (_) {
      if (mounted) showMessage(context, Messages.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vacant = _rooms.fold(0, (sum, r) => sum + r.vacant);
    final capacity = _rooms.fold(0, (sum, r) => sum + r.capacity);

    return Scaffold(
      appBar: AppBar(title: const Text('Room Availability')),
      body: Column(
        children: [
          UnderlineTabs<String>(
            tabs: [for (final name in hostelNames) (name, hostelLabel(name), null)],
            selected: _hostel,
            onChanged: (name) {
              setState(() => _hostel = name);
              _load();
            },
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
                        if (_rooms.isEmpty)
                          const EmptyState(
                            icon: Icons.meeting_room_outlined,
                            message: 'No rooms in this hostel',
                            hint: 'Rooms are added in the database.',
                          )
                        else ...[
                          SectionHeader(
                            '${_rooms.length} rooms',
                            trailing: Text('$vacant of $capacity beds vacant',
                                style: AppText.secondary),
                          ),
                          GroupedSection(
                            dividerIndent: AppSpacing.page,
                            children: [for (final room in _rooms) RoomRow(room)],
                          ),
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

/// One room: number, a row of small squares (filled = occupied,
/// outlined = vacant), "X of Y vacant" or a muted "Full" badge.
class RoomRow extends StatelessWidget {
  final Room room;

  const RoomRow(this.room, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.page, vertical: AppSpacing.row),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Room ${room.roomNo}', style: AppText.bodyMedium),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var bed = 1; bed <= room.capacity; bed++)
                      Container(
                        width: 12,
                        height: 12,
                        margin: const EdgeInsets.only(right: 5),
                        decoration: BoxDecoration(
                          color: bed <= room.occupied
                              ? AppColors.primary
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(2),
                          border: Border.all(
                            color: bed <= room.occupied
                                ? AppColors.primary
                                : AppColors.textMuted,
                            width: 1.2,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Capacity: ${room.capacity}   Occupied: ${room.occupied}   '
                  'Vacant: ${room.vacant}',
                  style: AppText.secondary,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (room.isFull)
            const Pill(
              label: 'Full',
              background: AppColors.cancelledBg,
              foreground: AppColors.textSecondary,
              showDot: false,
            )
          else
            Text('${room.vacant} of ${room.capacity} vacant',
                style: AppText.number.copyWith(fontSize: 14)),
        ],
      ),
    );
  }
}
