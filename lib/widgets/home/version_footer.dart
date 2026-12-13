import 'package:flutter/material.dart';

import '../../app_version.dart';
import '../../theme/app_theme.dart';

/// A quiet line with the app's version, at the foot of a page.
class VersionFooter extends StatelessWidget {
  const VersionFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Text(
        'Sollunga ${AppVersion.label.toLowerCase()}',
        key: const Key('home-version'),
        textAlign: TextAlign.center,
        style: TextStyle(color: AppTheme.muted(context), fontSize: 13),
      ),
    );
  }
}
