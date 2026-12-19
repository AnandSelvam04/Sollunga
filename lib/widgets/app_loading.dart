import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// What shows for the moment while saved progress loads: the app's mark and
/// a short, friendly line instead of a bare spinner.
class AppLoading extends StatelessWidget {
  const AppLoading({super.key, this.message = 'Getting your lessons ready'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 64,
              width: 64,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.accent],
                ),
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                  color: Colors.white, size: 32),
            ),
            const SizedBox(height: 20),
            const SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            const SizedBox(height: 14),
            Text(message, style: TextStyle(color: AppTheme.muted(context))),
          ],
        ),
      ),
    );
  }
}
