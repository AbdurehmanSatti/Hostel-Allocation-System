import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Divider indent for rows with a leading icon: 16 padding + 22 icon + 14 gap.
const double iconRowIndent = 52;

/// Divider indent for rows with a 36px avatar: 16 padding + 36 avatar + 14 gap.
const double avatarRowIndent = 66;

/// A white section with a 1px border; children are separated by dividers.
/// Like a settings screen group.
class GroupedSection extends StatelessWidget {
  final List<Widget> children;

  /// Left inset of the dividers (lines up with row text after an icon).
  final double dividerIndent;

  const GroupedSection({
    super.key,
    required this.children,
    this.dividerIndent = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radius - 1),
        child: Material(
          color: AppColors.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(indent: dividerIndent),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A row in a [GroupedSection]: leading outlined icon, title, optional
/// subtitle and a trailing widget (count, badge) plus a chevron if tappable.
class ListRow extends StatelessWidget {
  final IconData? icon;
  final Widget? leading; // used instead of [icon], e.g. an avatar
  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final Widget? trailing;
  final Color? titleColor;
  final VoidCallback? onTap;
  final bool showChevron;

  const ListRow({
    super.key,
    required this.title,
    this.icon,
    this.leading,
    this.subtitle,
    this.subtitleWidget,
    this.trailing,
    this.titleColor,
    this.onTap,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final lead = leading ??
        (icon == null
            ? null
            : Icon(icon, size: 22, color: titleColor ?? AppColors.primary));

    final content = Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.page, vertical: AppSpacing.row),
      child: Row(
        children: [
          if (lead != null) ...[lead, const SizedBox(width: 14)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppText.bodyMedium.copyWith(color: titleColor)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: AppText.secondary),
                ],
                if (subtitleWidget != null) ...[
                  const SizedBox(height: 2),
                  subtitleWidget!,
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          if (onTap != null && showChevron) ...[
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
          ],
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      highlightColor: AppColors.primaryTint,
      splashColor: AppColors.transparent,
      child: content,
    );
  }
}

/// Trailing count text for a [ListRow], e.g. "2".
class RowCount extends StatelessWidget {
  final String value;

  const RowCount(this.value, {super.key});

  @override
  Widget build(BuildContext context) =>
      Text(value, style: AppText.number.copyWith(color: AppColors.textSecondary));
}

/// Square initials avatar: radius 6, primary tint background, primary text.
class SquareAvatar extends StatelessWidget {
  final String name;
  final double size;

  const SquareAvatar(this.name, {super.key, this.size = 36});

  static String initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        initials(name),
        style: AppText.small.copyWith(
          color: AppColors.primary,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
