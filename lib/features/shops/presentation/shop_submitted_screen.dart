import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../application/shops_controller.dart';
import '../domain/shop.dart';

/// End of the add-shop flow: "sent for review", with what was filled in and
/// what can still be done later.
class ShopSubmittedScreen extends ConsumerWidget {
  const ShopSubmittedScreen({super.key, required this.shopId});

  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(shopByIdProvider(shopId)).value;
    final theme = Theme.of(context);
    final live = shop?.status == ShopStatus.approved;
    final l = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.6, end: 1),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.elasticOut,
                    builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(gradient: AppColors.brandGradient, shape: BoxShape.circle),
                      child: const Icon(Icons.check_rounded, color: Colors.white, size: 56),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    live ? l.allSet : l.sentForReview,
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    live ? l.submittedLive : l.submittedPending,
                    style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  if (shop != null) ...[
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          children: [
                            _Done(done: true, label: l.shopDetails, detail: shop.name),
                            _Done(
                              done: shop.photos.isNotEmpty,
                              label: l.photos,
                              detail: shop.photos.isEmpty ? l.photosAddLater : l.photosAdded(shop.photos.length),
                            ),
                            _Done(
                              done: shop.hasLocation,
                              label: l.mapLocation,
                              detail: shop.hasLocation ? l.pinned : l.locationAddLater,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key('submitted-done'),
                      onPressed: () => context.go('/shop/$shopId'),
                      child: Text(l.goToMyShop),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.done, required this.label, required this.detail});

  final bool done;
  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(
      done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
      color: done ? AppColors.success : AppColors.textSecondary,
    ),
    title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis),
  );
}
