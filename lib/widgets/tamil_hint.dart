import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A small Tamil line under an English meaning or rule, so learners can
/// check they have understood. Shows nothing when there is no Tamil.
class TamilHint extends StatelessWidget {
  const TamilHint(this.text, {super.key, this.fontSize = 14});

  final String? text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final tamil = text;
    if (tamil == null || tamil.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Container(
        key: const Key('tamil-hint'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text.rich(
          TextSpan(children: [
            TextSpan(
              text: 'தமிழில்  ',
              style: TextStyle(
                  color: AppTheme.muted(context),
                  fontSize: fontSize - 2,
                  fontWeight: FontWeight.w700),
            ),
            TextSpan(text: tamil, style: TextStyle(fontSize: fontSize)),
          ]),
        ),
      ),
    );
  }
}
