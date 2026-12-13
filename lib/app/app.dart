import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/settings/language.dart';
import '../l10n/l10n.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class ApnaDukaanApp extends ConsumerWidget {
  const ApnaDukaanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: ref.watch(languageProvider).locale,
      supportedLocales: AppLocalizations.supportedLocales,
      // material_ui's own delegates (dialogs, time picker, …), not flutter_localizations':
      // those are built for package:flutter/material.dart.
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
