import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/loading_screen.dart';
import 'theme/app_theme.dart';

/// The Smile Sessions app: opens on the loading screen, then moves to Home.
class SmileSessionsApp extends StatelessWidget {
  const SmileSessionsApp({
    super.key,
    this.loadingDuration = LoadingScreen.defaultDisplayDuration,
  });

  final Duration loadingDuration;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smile Sessions',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Builder(
        builder: (context) => LoadingScreen(
          displayDuration: loadingDuration,
          // Replace (not push) so the user cannot go back to the loading screen.
          onDone: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
          ),
        ),
      ),
    );
  }
}
