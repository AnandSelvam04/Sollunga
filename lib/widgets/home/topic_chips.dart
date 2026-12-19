import 'package:flutter/material.dart';

import '../../models/topic.dart';
import '../../theme/app_theme.dart';

/// A row of topics to pick from, with All first.
class TopicChips extends StatelessWidget {
  const TopicChips(
      {super.key, required this.selected, required this.onSelected});

  final Topic? selected;
  final ValueChanged<Topic?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          TopicChip(
            label: 'All',
            icon: Icons.grid_view_rounded,
            color: AppTheme.primary,
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final topic in Topic.values)
            TopicChip(
              label: topic.title,
              icon: topic.icon,
              color: topic.color,
              selected: selected == topic,
              onTap: () => onSelected(topic),
            ),
        ],
      ),
    );
  }
}

/// One topic in the row.
class TopicChip extends StatelessWidget {
  const TopicChip({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radius),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: selected ? color : color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppTheme.radius),
            ),
            child: Row(
              children: [
                Icon(icon, size: 17, color: selected ? Colors.white : color),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : color,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
