import 'package:flutter/material.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (actionLabel != null)
            SiahehGlassPillButton(
              label: actionLabel!,
              accentLime: true,
              onTap: onAction ?? () {},
            ),
        ],
      ),
    );
  }
}
