import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';

/// Add-shop flow: 0 Details → 1 Photos → 2 Location → "sent for review".
List<String> onboardingStepLabels(AppLocalizations l) => [l.stepDetails, l.photos, l.stepLocation];

/// Step indicator shown at the top of each add-shop screen.
class OnboardingSteps extends StatelessWidget {
  const OnboardingSteps({super.key, required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    final labels = onboardingStepLabels(context.l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.stepOf(current + 1, labels.length),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.8, color: AppColors.brand),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 5,
                      decoration: BoxDecoration(
                        color: i <= current ? AppColors.brand : AppColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (i < current) ...[
                          const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.brand),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            labels[i],
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: i == current ? FontWeight.w800 : FontWeight.w600,
                              color: i <= current ? AppColors.textPrimary : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Bottom action bar used by the edit and add-shop screens.
class OnboardingBar extends StatelessWidget {
  const OnboardingBar({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.primaryKey,
    this.outlinedPrimary = false,
    this.busy = false,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final Key? primaryKey;
  final bool outlinedPrimary;
  final bool busy;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final child = busy
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.6, color: outlinedPrimary ? AppColors.brand : Colors.white),
          )
        : Text(primaryLabel);
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            if (secondaryLabel != null) ...[
              TextButton(onPressed: busy ? null : onSecondary, child: Text(secondaryLabel!)),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: outlinedPrimary
                  ? OutlinedButton(key: primaryKey, onPressed: busy ? null : onPrimary, child: child)
                  : FilledButton(key: primaryKey, onPressed: busy ? null : onPrimary, child: child),
            ),
          ],
        ),
      ),
    );
  }
}
