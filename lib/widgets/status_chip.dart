import 'package:flutter/material.dart';

import '../models/application.dart';
import '../theme/app_theme.dart';

/// Status badge: small pill, 12px Medium text, with a 6px dot before it.
class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip(this.status, {super.key});

  static (Color bg, Color fg) colorsFor(String status) {
    switch (status) {
      case AppStatus.pending:
        return (AppColors.pendingBg, AppColors.pendingFg);
      case AppStatus.approved:
        return (AppColors.approvedBg, AppColors.approvedFg);
      case AppStatus.allocated:
        return (AppColors.allocatedBg, AppColors.allocatedFg);
      case AppStatus.rejected:
        return (AppColors.rejectedBg, AppColors.rejectedFg);
      case AppStatus.cancellationRequested:
        return (AppColors.cancelReqBg, AppColors.cancelReqFg);
      default: // Cancelled, "Not applied"
        return (AppColors.cancelledBg, AppColors.cancelledFg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = colorsFor(status);
    return Pill(label: status, background: bg, foreground: fg);
  }
}

/// A status badge with a small secondary line under it, right-aligned
/// (e.g. the date or department in list rows).
class BadgeWithNote extends StatelessWidget {
  final String status;
  final String note;

  const BadgeWithNote({super.key, required this.status, required this.note});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        StatusChip(status),
        if (note.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(note, style: AppText.secondary),
        ],
      ],
    );
  }
}

/// The pill used by [StatusChip]; also used for the muted "Full" label.
class Pill extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  final bool showDot;

  const Pill({
    super.key,
    required this.label,
    this.background = AppColors.cancelledBg,
    this.foreground = AppColors.textSecondary,
    this.showDot = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 3, 9, 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration:
                  BoxDecoration(color: foreground, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(label, style: AppText.small.copyWith(color: foreground)),
        ],
      ),
    );
  }
}
