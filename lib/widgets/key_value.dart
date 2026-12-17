import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'grouped_list.dart';
import 'section_header.dart';

/// Key-value row: label on the left (secondary colour), value on the right.
class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const InfoRow(this.label, this.value, {super.key, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.page, vertical: AppSpacing.row),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 5, child: Text(label, style: AppText.label)),
          const SizedBox(width: 12),
          Expanded(
            flex: 7,
            child: Text(
              value.isEmpty ? '-' : value,
              textAlign: TextAlign.right,
              style: AppText.bodyMedium.copyWith(color: valueColor),
            ),
          ),
        ],
      ),
    );
  }
}

/// An uppercase section label followed by a bordered group of [InfoRow]s.
class DetailSection extends StatelessWidget {
  final String title;
  final List<Widget> rows;

  const DetailSection({super.key, required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title),
          GroupedSection(dividerIndent: AppSpacing.page, children: rows),
        ],
      ),
    );
  }
}
