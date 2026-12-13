import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/feedback_views.dart';
import '../application/session_controller.dart';

/// Shown while the saved session is checked. The router moves on by itself;
/// this screen only needs to handle the "offline at startup" case.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.brandGradient),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogo(size: 84, onDark: true),
                const SizedBox(height: 20),
                Text(
                  context.l10n.appTitle,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(context.l10n.splashTagline, style: TextStyle(color: Colors.white.withValues(alpha: 0.8))),
                const SizedBox(height: 40),
                if (session.hasError && !session.isLoading)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Card(
                      child: ErrorView(
                        error: session.error!,
                        onRetry: () => ref.read(sessionProvider.notifier).retry(),
                      ),
                    ),
                  )
                else
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
