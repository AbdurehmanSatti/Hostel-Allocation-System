import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// One bordered container split into columns by vertical dividers.
/// Each column: a number (tabular figures) with a label under it.
class MetricsStrip extends StatelessWidget {
  final List<(String value, String label)> items;

  const MetricsStrip({super.key, required this.items});

  /// Columns with a long word in the label (e.g. "applications") get more
  /// width so the word is never cut.
  static int _flexFor(String label) {
    final longest = label
        .split(' ')
        .fold(0, (max, word) => word.length > max ? word.length : max);
    return longest < 8 ? 8 : longest;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0)
                const VerticalDivider(width: 1, color: AppColors.border),
              Expanded(
                flex: _flexFor(items[i].$2),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 14, 8, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(items[i].$1, style: AppText.metric),
                      const SizedBox(height: 4),
                      Text(items[i].$2,
                          style: AppText.secondary.copyWith(fontSize: 12),
                          maxLines: 2),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Thin 6px progress bar with rounded ends.
class ThinProgressBar extends StatelessWidget {
  final double value; // 0..1

  const ThinProgressBar(this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: 6,
        color: AppColors.primary,
        backgroundColor: AppColors.progressTrack,
      ),
    );
  }
}
