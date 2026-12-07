import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Shown when something unexpected goes wrong.
/// Spec: docs/specs/phase-4-behavior-polish.md (ER-1, ER-2).
/// Scrolls, so large text sizes and landscape still fit.
class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('error-screen'),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 48,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ExcludeSemantics(
                        child: Icon(
                          Icons.error_outline,
                          size: 56,
                          color: AppColors.azureDeep,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Something went wrong',
                        textAlign: TextAlign.center,
                        style: AppText.sectionTitle,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Smile Sessions ran into a problem. Please try again.',
                        textAlign: TextAlign.center,
                        style: AppText.sectionBody,
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        key: const Key('error-retry'),
                        onPressed: onRetry,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primaryButton,
                          foregroundColor: AppColors.white,
                          minimumSize: const Size(160, 52),
                          shape: const StadiumBorder(),
                          textStyle: AppText.button,
                        ),
                        child: const Text('Try again'),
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
