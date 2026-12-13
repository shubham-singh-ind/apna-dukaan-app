import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../application/shops_controller.dart';
import 'widgets/shop_tile.dart';

/// Bottom sheet to jump between shops or add a new one.
Future<void> showShopSwitcher(BuildContext context, {required String currentShopId}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => _ShopSwitcher(currentShopId: currentShopId, parentContext: context),
  );
}

class _ShopSwitcher extends ConsumerWidget {
  const _ShopSwitcher({required this.currentShopId, required this.parentContext});

  final String currentShopId;
  final BuildContext parentContext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shops = ref.watch(myShopsProvider).value ?? const [];
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(context.l10n.switchShop, style: Theme.of(context).textTheme.titleLarge),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: shops.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final shop = shops[i];
                  return ShopTile(
                    shop: shop,
                    selected: shop.id == currentShopId,
                    onTap: () {
                      Navigator.of(context).pop();
                      if (shop.id != currentShopId) parentContext.go('/shop/${shop.id}');
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brand,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  parentContext.push('/shops/new');
                },
                icon: const Icon(Icons.add_business_rounded),
                label: Text(context.l10n.addNewShop),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
