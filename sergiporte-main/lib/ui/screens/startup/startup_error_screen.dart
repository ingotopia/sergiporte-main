import 'package:flutter/material.dart';

import '../../../core/theme/app_colours.dart';
import '../../widgets/common.dart';

/// Shown when start-up fails (the database could not be opened or the
/// bundled catalogue could not be read), so the app never hangs on the
/// splash.
class StartupErrorScreen extends StatelessWidget {
  const StartupErrorScreen({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColours.cream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: EmptyState(
              icon: Icons.error_outline,
              title: 'Não foi possível preparar o Sergiporte',
              message: 'Os dados guardados no aparelho não foram alterados. Tente de novo; se o '
                  'problema continuar, feche o app e abra outra vez.',
              action: FilledButton(onPressed: onRetry, child: const Text('Tentar de novo')),
            ),
          ),
        ),
      ),
    );
  }
}
