import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Shown while the app starts up, then calls [onDone].
///
/// Spec: Technical Spec, Section 6, Primary flow: the user sees a loading page,
/// and within less than 2 seconds is taken to the Home page.
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({
    super.key,
    required this.onDone,
    this.displayDuration = defaultDisplayDuration,
  });

  /// How long the loading screen is shown. Kept under the spec's 2 seconds,
  /// which leaves room for the screen change to Home.
  static const Duration defaultDisplayDuration = Duration(milliseconds: 1500);

  final VoidCallback onDone;
  final Duration displayDuration;

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.displayDuration, widget.onDone);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Semantics(
        container: true,
        label: 'Smile Sessions is loading',
        child: ExcludeSemantics(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/smile-sessions-logo.png',
                        key: const Key('loading-logo'),
                        width: 140,
                        height: 140,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Smile Sessions',
                        textAlign: TextAlign.center,
                        style: AppText.loadingTitle,
                      ),
                      const SizedBox(height: 28),
                      const CircularProgressIndicator(
                        color: AppColors.azureDeep,
                        strokeWidth: 3,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
