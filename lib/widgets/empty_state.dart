import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Small outlined icon, one line of text and a secondary hint,
/// left-aligned inside a bordered section.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? hint;

  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.page),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: AppColors.textMuted),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message, style: AppText.bodyMedium),
                if (hint != null) ...[
                  const SizedBox(height: 2),
                  Text(hint!, style: AppText.secondary),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
