import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/feedback_views.dart';
import '../../auth/application/session_controller.dart';
import '../application/shops_controller.dart';
import 'widgets/shop_tile.dart';

/// "My shops". With exactly one shop the owner is taken straight to it
/// (unless they came here on purpose with [showAll]).
class ShopsListScreen extends ConsumerStatefulWidget {
  const ShopsListScreen({super.key, this.showAll = false});

  final bool showAll;

  @override
  ConsumerState<ShopsListScreen> createState() => _ShopsListScreenState();
}

class _ShopsListScreenState extends ConsumerState<ShopsListScreen> {
  bool _autoOpened = false;

  void _maybeOpenOnlyShop(List shops) {
    if (widget.showAll || _autoOpened || shops.length != 1) return;
    _autoOpened = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go('/shop/${shops.first.id}');
    });
  }

  Future<void> _refresh() async {
    try {
      await ref.read(myShopsProvider.notifier).refresh();
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.apiError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final shops = ref.watch(myShopsProvider);
    final owner = ref.watch(currentOwnerProvider);
    shops.whenData(_maybeOpenOnlyShop);
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(padding: EdgeInsets.all(8), child: AppLogo(size: 40)),
        title: Text(l.myShops),
        actions: [
          IconButton(
            tooltip: l.account,
            onPressed: () => context.push('/account'),
            icon: CircleAvatar(radius: 16, child: Text(owner?.initials ?? '?', style: const TextStyle(fontSize: 12))),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: shops.hasValue && shops.value!.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/shops/new'),
              icon: const Icon(Icons.add_business_rounded),
              label: Text(l.addShop),
            )
          : null,
      body: switch (shops) {
        AsyncValue(:final value?) when value.isEmpty => EmptyState(
          icon: Icons.storefront_outlined,
          title: l.noShopsTitle,
          message: l.noShopsBody,
          action: FilledButton.icon(
            onPressed: () => context.push('/shops/new'),
            icon: const Icon(Icons.add_business_rounded),
            label: Text(l.addYourShop),
          ),
        ),
        AsyncValue(:final value?) => RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            itemCount: value.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              if (i == 0) {
                final first = owner?.name.trim().split(' ').first ?? '';
                return Text(
                  first.isEmpty ? l.shopsGreetingNoName : l.shopsGreeting(first),
                  style: Theme.of(context).textTheme.bodyMedium,
                );
              }
              final shop = value[i - 1];
              return ShopTile(shop: shop, onTap: () => context.push('/shop/${shop.id}'));
            },
          ),
        ),
        AsyncValue(:final error?) => ErrorView(error: error, onRetry: () => ref.invalidate(myShopsProvider)),
        _ => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 3,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, _) => const ShopTileSkeleton(),
        ),
      },
    );
  }
}
