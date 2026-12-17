import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Uppercase section label above a group, e.g. "ACTIONS".
class SectionHeader extends StatelessWidget {
  final String title;

  /// Optional text or widget on the right (e.g. a count).
  final Widget? trailing;

  const SectionHeader(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Row(
        children: [
          Expanded(child: Text(title.toUpperCase(), style: AppText.sectionLabel)),
          ?trailing,
        ],
      ),
    );
  }
}

/// Large page title with an optional secondary line under it.
class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;

  const PageHeader(this.title, {super.key, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, AppSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.pageTitle),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: AppText.secondary.copyWith(fontSize: 14)),
          ],
        ],
      ),
    );
  }
}
