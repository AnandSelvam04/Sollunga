import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'state/progress_controller.dart';
import 'theme/app_theme.dart';

class SollungaApp extends StatelessWidget {
  const SollungaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProgressController(),
      child: MaterialApp(
        title: 'Sollunga',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const HomeScreen(),
      ),
    );
  }
}
