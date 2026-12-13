import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/settings/language.dart';
import '../../../l10n/l10n.dart';
import '../../auth/application/session_controller.dart';
import '../../settings/presentation/language_sheet.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.signOutTitle),
        content: Text(l.signOutBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l.signOut)),
        ],
      ),
    );
    if (ok == true) await ref.read(sessionProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owner = ref.watch(currentOwnerProvider);
    final theme = Theme.of(context);
    final l = context.l10n;
    final language = ref.watch(languageProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.account)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.brand,
                    child: Text(
                      owner?.initials ?? '?',
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(owner?.name ?? '', style: theme.textTheme.titleLarge),
                        Text('@${owner?.username ?? ''}', style: theme.textTheme.bodySmall),
                        if (owner?.phone != null) Text(owner!.phone!, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.storefront_outlined),
                  title: Text(l.myShops),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/shops?all=1'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: Text(l.changePassword),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/account/password'),
                ),
                const Divider(),
                ListTile(
                  key: const Key('account-language'),
                  leading: const Icon(Icons.translate_rounded),
                  title: Text(l.language),
                  subtitle: Text(language.nativeName),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showLanguageSheet(context),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: AppColors.danger),
                  title: Text(
                    l.signOut,
                    style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600),
                  ),
                  onTap: () => _signOut(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(l.accountHelp, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
