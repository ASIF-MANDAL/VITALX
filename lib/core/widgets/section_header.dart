import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';
import 'pressable.dart';

/// Consistent section title with optional overline, subtitle and action link.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.overline,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.actionIcon = Icons.arrow_forward_rounded,
    this.trailing,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String? overline;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData actionIcon;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (overline != null) ...[
                  Row(
                    children: [
                      Container(width: 14, height: 2, color: c.limeInk.withValues(alpha: 0.9)),
                      const SizedBox(width: 8),
                      Text(overline!.toUpperCase(), style: VxType.overline(c, color: c.limeInk)),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                Text(title, style: context.t.headlineMedium),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!, style: context.t.bodySmall),
                ],
              ],
            ),
          ),
          ?trailing,
          if (actionLabel != null)
            Padding(
              padding: const EdgeInsets.only(left: 10, bottom: 2),
              child: VxLink(label: actionLabel!, onTap: onAction, icon: actionIcon),
            ),
        ],
      ),
    );
  }
}

/// Header used on pushed sub-screens: circular back button, overline, title,
/// optional subtitle and trailing action.
class VxSubHeader extends StatelessWidget {
  const VxSubHeader({
    super.key,
    required this.overline,
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 20, 0),
  });

  final String overline;
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          VxIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Back',
            onTap: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  overline.toUpperCase(),
                  style: VxType.overline(c, size: 9.5, spacing: 1.5, color: c.limeInk),
                ),
                const SizedBox(height: 3),
                Text(title, style: context.t.headlineMedium!.copyWith(fontSize: 22)),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(subtitle!, style: context.t.bodySmall),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
        ],
      ),
    );
  }
}
