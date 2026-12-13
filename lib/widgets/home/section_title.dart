import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// A heading on the home page, with an optional note on the right.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        if (trailing != null)
          Text(trailing!,
              style: TextStyle(color: AppTheme.muted(context), fontSize: 12.5)),
      ],
    );
  }
}
