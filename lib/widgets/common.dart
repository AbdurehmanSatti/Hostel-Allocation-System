import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Spinner shown while a screen loads.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
}

/// Small spinner used inside buttons.
class ButtonSpinner extends StatelessWidget {
  const ButtonSpinner({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
            strokeWidth: 2, color: AppColors.onPrimary),
      );
}

/// A form field with its label above it.
class LabeledField extends StatelessWidget {
  final String label;
  final Widget child;
  final bool optional;

  const LabeledField({
    super.key,
    required this.label,
    required this.child,
    this.optional = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.page),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(label,
                  style: AppText.small
                      .copyWith(fontSize: 13, color: AppColors.textSecondary)),
              if (optional) ...[
                const SizedBox(width: 6),
                Text('Optional', style: AppText.secondary.copyWith(fontSize: 12)),
              ],
            ],
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

/// White bar pinned to the bottom of a screen with a 1px top border.
/// Holds the screen's main actions.
class BottomActionBar extends StatelessWidget {
  final List<Widget> children;

  const BottomActionBar({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.page, AppSpacing.row, AppSpacing.page, AppSpacing.row),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.row),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontal text tabs with an underline under the selected one.
/// Used for the status filter and the hostel selector.
class UnderlineTabs<T> extends StatelessWidget {
  final List<(T value, String label, int? count)> tabs;
  final T selected;
  final ValueChanged<T> onChanged;

  const UnderlineTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          for (final (value, label, count) in tabs)
            _Tab(
              key: Key('tab_$label'),
              label: label,
              count: count,
              selected: value == selected,
              onTap: () => onChanged(value),
            ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  const _Tab({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      splashColor: AppColors.transparent,
      highlightColor: AppColors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.primary : AppColors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Row(
          children: [
            Text(label,
                style: AppText.bodyMedium.copyWith(
                    fontSize: 14,
                    color: color,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500)),
            if (count != null) ...[
              const SizedBox(width: 6),
              Text('$count',
                  style: AppText.number.copyWith(
                      fontSize: 13,
                      color: selected ? AppColors.primary : AppColors.textMuted)),
            ],
          ],
        ),
      ),
    );
  }
}
