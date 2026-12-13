import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/widgets/feedback_views.dart';
import '../../../shared/widgets/shop_image.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../auth/application/session_controller.dart';
import '../application/shops_controller.dart';
import '../domain/shop.dart';
import 'shop_switcher_sheet.dart';
import 'widgets/location_preview.dart';
import 'widgets/open_now_card.dart';

/// Dashboard for one shop: cover, status, profile checklist and section cards
/// that open the edit screens.
class ShopHomeScreen extends ConsumerWidget {
  const ShopHomeScreen({super.key, required this.shopId});

  final String shopId;

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(myShopsProvider.notifier).refresh();
    } on ApiException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(shopByIdProvider(shopId));
    return switch (shop) {
      AsyncValue(:final value?) => _ShopHome(shop: value, onRefresh: () => _refresh(context, ref)),
      AsyncValue(hasValue: true) => Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Shop not found',
          message: "This shop isn't in your account.",
          action: FilledButton(onPressed: () => context.go('/shops?all=1'), child: const Text('Go to my shops')),
        ),
      ),
      AsyncValue(:final error?) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(error: error, onRetry: () => ref.invalidate(myShopsProvider)),
      ),
      _ => const _ShopHomeSkeleton(),
    };
  }
}

class _ShopHome extends ConsumerStatefulWidget {
  const _ShopHome({required this.shop, required this.onRefresh});

  final Shop shop;
  final Future<void> Function() onRefresh;

  @override
  ConsumerState<_ShopHome> createState() => _ShopHomeState();
}

class _ShopHomeState extends ConsumerState<_ShopHome> {
  static const _coverHeight = 230.0;
  final _scroll = ScrollController();
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    // Show the shop name in the top bar only once the cover has scrolled away
    // (the header below the cover already shows it).
    _scroll.addListener(() {
      final collapsed = _scroll.hasClients && _scroll.offset > _coverHeight - kToolbarHeight - 24;
      if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shop = widget.shop;
    final onRefresh = widget.onRefresh;
    final theme = Theme.of(context);
    final owner = ref.watch(currentOwnerProvider);
    final shopCount = ref.watch(myShopsProvider).value?.length ?? 1;
    void editDetails() => context.push('/shop/${shop.id}/details');
    void editPhotos() => context.push('/shop/${shop.id}/photos');
    void editLocation() => context.push('/shop/${shop.id}/location');
    void editHours() => context.push('/shop/${shop.id}/hours');
    Future<void> setOpenNow(bool? open) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await ref.read(myShopsProvider.notifier).setOpenNow(shop.id, open);
        HapticFeedback.mediumImpact();
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(switch (open) {
                true => 'Customers now see your shop as open.',
                false => 'Customers now see your shop as closed.',
                null => 'Customers now see your usual hours.',
              }),
            ),
          );
      } on ApiException catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: onRefresh,
        edgeOffset: 120,
        child: CustomScrollView(
          controller: _scroll,
          slivers: [
            SliverAppBar(
              pinned: true,
              stretch: true,
              expandedHeight: _coverHeight,
              backgroundColor: AppColors.brandDark,
              foregroundColor: Colors.white,
              title: AnimatedOpacity(
                opacity: _collapsed ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                child: Text(shop.name, style: const TextStyle(color: Colors.white)),
              ),
              actions: [
                IconButton(
                  tooltip: shopCount > 1 ? 'Switch shop' : 'Add another shop',
                  icon: const Icon(Icons.swap_horiz_rounded),
                  onPressed: () => showShopSwitcher(context, currentShopId: shop.id),
                ),
                IconButton(
                  tooltip: 'Account',
                  onPressed: () => context.push('/account'),
                  icon: CircleAvatar(
                    radius: 15,
                    backgroundColor: Colors.white,
                    child: Text(
                      owner?.initials ?? '?',
                      style: const TextStyle(fontSize: 11, color: AppColors.brand, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [StretchMode.zoomBackground],
                background: shop.coverUrl == null
                    ? _EmptyCover(onTap: editPhotos)
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          ShopImage(url: shop.coverUrl, radius: 0, iconSize: 64),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0x99000000), Color(0x00000000), Color(0x66000000)],
                                stops: [0, 0.45, 1],
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              sliver: SliverList.list(
                children: [
                  _Header(
                    shop: shop,
                    onSwitch: shopCount > 1 ? () => showShopSwitcher(context, currentShopId: shop.id) : null,
                  ),
                  const SizedBox(height: 16),
                  // Daily open/closed only matters once customers can see the shop.
                  if (shop.isLive) ...[
                    OpenNowCard(shop: shop, onSet: setOpenNow, onEditHours: editHours),
                    const SizedBox(height: 16),
                  ],
                  _StatusBanner(shop: shop, onEdit: editDetails),
                  const SizedBox(height: 16),
                  _ProfileChecklist(
                    shop: shop,
                    onDetails: editDetails,
                    onPhotos: editPhotos,
                    onLocation: editLocation,
                    onHours: editHours,
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    icon: Icons.storefront_outlined,
                    title: 'Shop details',
                    onTap: editDetails,
                    children: [
                      _InfoRow(label: 'Category', value: shop.category.name),
                      _InfoRow(label: 'Address', value: '${shop.address}\n${shop.locality.label}'),
                      _InfoRow(label: 'About', value: shop.description, placeholder: 'Tell customers what you sell'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    icon: Icons.call_outlined,
                    title: 'Contact',
                    onTap: editDetails,
                    children: [
                      _InfoRow(label: 'Phone', value: shop.phone, placeholder: 'Add a phone number'),
                      _InfoRow(label: 'WhatsApp', value: shop.whatsapp, placeholder: 'Add a WhatsApp number'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    icon: Icons.schedule_outlined,
                    title: 'Opening hours',
                    onTap: editHours,
                    children: [
                      if (shop.weeklyHours == null)
                        Text(
                          shop.hours?.isNotEmpty == true
                              ? '${shop.hours}\nSet day-by-day hours so customers see when you are open.'
                              : 'Not set. Add your hours so customers know when you are open.',
                          style: theme.textTheme.bodySmall,
                        )
                      else ...[
                        _WeekSummary(hours: shop.weeklyHours!),
                        if (shop.hours?.isNotEmpty == true) ...[
                          const SizedBox(height: 6),
                          Text(shop.hours!, style: theme.textTheme.bodySmall),
                        ],
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    icon: Icons.photo_library_outlined,
                    title: 'Photos',
                    trailing: Text('${shop.photos.length}', style: theme.textTheme.titleSmall),
                    onTap: editPhotos,
                    children: [
                      if (shop.photos.isEmpty)
                        Text(
                          'Shops with photos get many more visits. Add your shop front and products.',
                          style: theme.textTheme.bodySmall,
                        )
                      else
                        SizedBox(
                          height: 76,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: shop.photos.length,
                            separatorBuilder: (_, _) => const SizedBox(width: 8),
                            itemBuilder: (_, i) => SizedBox(width: 76, child: ShopImage(url: shop.photos[i].url)),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    icon: Icons.location_on_outlined,
                    title: 'Map location',
                    onTap: editLocation,
                    children: [
                      if (shop.hasLocation) ...[
                        LocationPreview(lat: shop.lat!, lng: shop.lng!),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        shop.hasLocation
                            ? 'Customers can get directions to your shop.'
                            : 'Not set yet. Customers use it to find you and get directions.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  if (shop.publicUrl != null) ...[
                    const SizedBox(height: 20),
                    OutlinedButton.icon(
                      onPressed: () => launchUrl(Uri.parse(shop.publicUrl!), mode: LaunchMode.externalApplication),
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: const Text('View on Apna Dukaan'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cover area when the shop has no photos yet: brand gradient + a nudge.
class _EmptyCover extends StatelessWidget {
  const _EmptyCover({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.brandGradient),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            bottom: -40,
            child: Icon(Icons.storefront_rounded, size: 220, color: Colors.white.withValues(alpha: 0.08)),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: OutlinedButton.icon(
                onPressed: onTap,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.6)),
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(Icons.add_a_photo_outlined),
                label: const Text('Add a cover photo'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.shop, this.onSwitch});

  final Shop shop;
  final VoidCallback? onSwitch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = Row(
      children: [
        Flexible(child: Text(shop.name, style: theme.textTheme.headlineSmall)),
        if (shop.verified) ...[
          const SizedBox(width: 6),
          const Tooltip(
            message: 'Verified by Apna Dukaan',
            child: Icon(Icons.verified_rounded, color: AppColors.brand, size: 22),
          ),
        ],
        if (onSwitch != null) const Icon(Icons.expand_more_rounded, color: AppColors.textSecondary),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        onSwitch == null ? title : InkWell(borderRadius: BorderRadius.circular(8), onTap: onSwitch, child: title),
        const SizedBox(height: 4),
        Text(
          '${shop.category.name} · ${shop.locality.label}',
          style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 10),
        StatusChip(shop: shop),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.shop, required this.onEdit});

  final Shop shop;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return switch (shop) {
      Shop(status: ShopStatus.pending) => const MessageBanner(
        tone: BannerTone.warning,
        message:
            "We're reviewing your shop. It will appear on Apna Dukaan once approved. You can keep editing meanwhile.",
      ),
      Shop(status: ShopStatus.rejected) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MessageBanner(
            message:
                'Changes needed: ${shop.rejectedReason ?? 'please review your shop details'}. '
                'Update your shop and it will be sent for review again.',
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit details'),
            ),
          ),
        ],
      ),
      Shop(isActive: false) => const MessageBanner(
        tone: BannerTone.info,
        icon: Icons.visibility_off_outlined,
        message: 'This shop is hidden from customers. Contact the Apna Dukaan team to make it visible again.',
      ),
      _ => const MessageBanner(
        tone: BannerTone.success,
        message: 'Your shop is live. Customers nearby can find it on Apna Dukaan.',
      ),
    };
  }
}

class _ProfileChecklist extends StatelessWidget {
  const _ProfileChecklist({
    required this.shop,
    required this.onDetails,
    required this.onPhotos,
    required this.onLocation,
    required this.onHours,
  });

  final Shop shop;
  final VoidCallback onDetails;
  final VoidCallback onPhotos;
  final VoidCallback onLocation;
  final VoidCallback onHours;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = [
      (shop.photos.length >= 3, 'Add at least 3 photos', Icons.photo_camera_outlined, onPhotos),
      (shop.hasLocation, 'Pin your shop on the map', Icons.location_on_outlined, onLocation),
      ((shop.description ?? '').trim().length >= 30, 'Describe what you sell', Icons.notes_rounded, onDetails),
      ((shop.phone ?? '').isNotEmpty, 'Add a phone number', Icons.call_outlined, onDetails),
      ((shop.whatsapp ?? '').isNotEmpty, 'Add WhatsApp', Icons.chat_outlined, onDetails),
      (shop.weeklyHours != null, 'Add opening hours', Icons.schedule_outlined, onHours),
    ];
    final done = items.where((i) => i.$1).length;
    final todo = items.where((i) => !i.$1).toList();
    if (todo.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 48,
                  height: 48,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: done / items.length,
                        strokeWidth: 5,
                        backgroundColor: AppColors.border,
                        strokeCap: StrokeCap.round,
                      ),
                      Text(
                        '${(done * 100 / items.length).round()}%',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Complete your shop profile', style: theme.textTheme.titleMedium),
                      Text('Complete shops get more customers.', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final item in todo.take(3))
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(item.$3, color: AppColors.brand),
                title: Text(item.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: item.$4,
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.children,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: const Color(0xFFEEF2FF), borderRadius: BorderRadius.circular(10)),
                    child: Icon(icon, color: AppColors.brand, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
                  if (trailing != null) ...[trailing!, const SizedBox(width: 8)],
                  const Icon(Icons.edit_outlined, size: 20, color: AppColors.textSecondary),
                ],
              ),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Mon–Sun hours, today in bold.
class _WeekSummary extends StatelessWidget {
  const _WeekSummary({required this.hours});
  final WeeklyHours hours;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().weekday - 1; // 0 = Monday
    return Column(
      children: [
        for (var i = 0; i < 7; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 84,
                  child: Text(
                    WeeklyHours.dayNames[i].substring(0, 3) + (i == today ? ' · Today' : ''),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: i == today ? FontWeight.w800 : FontWeight.w500,
                      color: i == today ? AppColors.brand : AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    WeeklyHours.formatDay(hours[WeeklyHours.dayKeys[i]]),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: i == today ? FontWeight.w800 : FontWeight.w500,
                      color: hours[WeeklyHours.dayKeys[i]].isEmpty ? AppColors.textSecondary : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.placeholder});

  final String label;
  final String? value;
  final String? placeholder;

  @override
  Widget build(BuildContext context) {
    final empty = value == null || value!.trim().isEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 84, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(
            child: Text(
              empty ? (placeholder ?? '—') : value!,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: empty
                  ? const TextStyle(color: AppColors.brand, fontWeight: FontWeight.w600)
                  : const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopHomeSkeleton extends StatelessWidget {
  const _ShopHomeSkeleton();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: const Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Skeleton(height: 180, radius: 16),
          SizedBox(height: 20),
          Skeleton(width: 220, height: 24),
          SizedBox(height: 10),
          Skeleton(width: 160, height: 14),
          SizedBox(height: 24),
          Skeleton(height: 120, radius: 16),
          SizedBox(height: 12),
          Skeleton(height: 120, radius: 16),
        ],
      ),
    ),
  );
}
