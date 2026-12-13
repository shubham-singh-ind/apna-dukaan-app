import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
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
                    live ? 'All set!' : 'Sent for review',
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    live
                        ? 'Your shop is live on Apna Dukaan.'
                        : 'The Apna Dukaan team will check your shop and make it visible to customers. '
                              'You can keep improving it while you wait.',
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
                            _Done(done: true, label: 'Shop details', detail: shop.name),
                            _Done(
                              done: shop.photos.isNotEmpty,
                              label: 'Photos',
                              detail: shop.photos.isEmpty ? 'Add later for more visits' : '${shop.photos.length} added',
                            ),
                            _Done(
                              done: shop.hasLocation,
                              label: 'Map location',
                              detail: shop.hasLocation ? 'Pinned' : 'Add later so customers can find you',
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
                      child: const Text('Go to my shop'),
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
