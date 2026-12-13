import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/settings/language.dart';
import '../../../l10n/l10n.dart';

/// Bottom sheet to pick the app language. Used from the login screen and Account.
Future<void> showLanguageSheet(BuildContext context) =>
    showModalBottomSheet<void>(context: context, showDragHandle: true, builder: (_) => const _LanguageSheet());

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(languageProvider);
    final l = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.chooseLanguage, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(l.chooseLanguageHint, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            for (final language in AppLanguage.values) ...[
              _LanguageOption(
                language: language,
                selected: language == current,
                onTap: () async {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pop();
                  await ref.read(languageProvider.notifier).set(language);
                },
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({required this.language, required this.selected, required this.onTap});

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFEEF2FF) : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? AppColors.brand : AppColors.border, width: selected ? 1.6 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('language-${language.name}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? AppColors.brand : AppColors.neutralBg,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  language == AppLanguage.en ? 'A' : 'अ',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(language.nativeName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    if (language.nativeName != language.englishName)
                      Text(language.englishName, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                color: selected ? AppColors.brand : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
