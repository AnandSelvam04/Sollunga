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
    const tamilColor = Color(0xFFF59E0B);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Container(
        key: const Key('tamil-hint'),
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: BoxDecoration(
          color: tamilColor.withOpacity(0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: tamilColor.withOpacity(0.35)),
        ),
        child: Text.rich(
          TextSpan(children: [
            TextSpan(
              text: 'தமிழில்\n',
              style: TextStyle(
                  color: AppTheme.readable(context, tamilColor),
                  fontSize: fontSize - 2,
                  fontWeight: FontWeight.w800),
            ),
            TextSpan(
                text: tamil,
                style: TextStyle(fontSize: fontSize, height: 1.45)),
          ]),
        ),
      ),
    );
  }
}
