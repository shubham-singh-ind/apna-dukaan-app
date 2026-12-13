import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/location/location_service.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/widgets/feedback_views.dart';
import '../application/shops_controller.dart';
import '../domain/shop.dart';
import 'widgets/onboarding_steps.dart';

/// OpenStreetMap tiles (no API key). Null in widget tests (no network).
/// OSM's tile policy asks for a real User-Agent, set from [_userAgent].
final mapTileUrlProvider = Provider<String?>((_) => 'https://tile.openstreetmap.org/{z}/{x}/{y}.png');
const _userAgent = 'store.apnadukaan.app';

/// Where the map starts when the shop has no pin yet (centre of India).
const _fallbackCenter = LatLng(22.5, 79.0);

/// Full-screen map with a fixed centre pin: move the map under the pin, or tap
/// "Use my location", then save. With [onboarding] it is the last add-shop step.
class LocationPickerScreen extends ConsumerWidget {
  const LocationPickerScreen({super.key, required this.shopId, this.onboarding = false});

  final String shopId;
  final bool onboarding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(shopByIdProvider(shopId));
    return switch (shop) {
      AsyncValue(:final value?) => _Picker(shop: value, onboarding: onboarding),
      AsyncValue(hasValue: true) => Scaffold(
        appBar: AppBar(title: const Text('Map location')),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Shop not found',
          message: "This shop isn't in your account.",
        ),
      ),
      AsyncValue(:final error?) => Scaffold(
        appBar: AppBar(title: const Text('Map location')),
        body: ErrorView(error: error, onRetry: () => ref.invalidate(myShopsProvider)),
      ),
      _ => Scaffold(
        appBar: AppBar(title: const Text('Map location')),
        body: const SizedBox.shrink(),
      ),
    };
  }
}

class _Picker extends ConsumerStatefulWidget {
  const _Picker({required this.shop, required this.onboarding});

  final Shop shop;
  final bool onboarding;

  @override
  ConsumerState<_Picker> createState() => _PickerState();
}

class _PickerState extends ConsumerState<_Picker> {
  final _map = MapController();
  late final LatLng? _initial = widget.shop.hasLocation ? LatLng(widget.shop.lat!, widget.shop.lng!) : null;
  late final _center = ValueNotifier<LatLng>(_initial ?? _fallbackCenter);

  /// The owner moved the map or used their location since opening.
  bool _touched = false;
  bool _locating = false;
  bool _saving = false;

  @override
  void dispose() {
    _center.dispose();
    _map.dispose();
    super.dispose();
  }

  void _toast(String message, {SnackBarAction? action}) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), action: action));

  Future<void> _useMyLocation() async {
    setState(() => _locating = true);
    final service = ref.read(locationServiceProvider);
    try {
      final here = await service.current();
      if (!mounted) return;
      _map.move(here, 18);
      _center.value = here;
      HapticFeedback.lightImpact();
      setState(() => _touched = true);
    } on LocationFailure catch (e) {
      if (!mounted) return;
      _toast(
        e.message,
        action: e.fix == LocationFix.none
            ? null
            : SnackBarAction(label: 'Settings', onPressed: () => service.openSettings(e.fix)),
      );
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _zoom(double by) {
    final camera = _map.camera;
    _map.move(camera.center, (camera.zoom + by).clamp(3, 19));
  }

  Future<void> _save() async {
    final c = _center.value;
    setState(() => _saving = true);
    try {
      await ref.read(myShopsProvider.notifier).setLocation(widget.shop.id, _round(c.latitude), _round(c.longitude));
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      if (widget.onboarding) {
        context.go('/shop/${widget.shop.id}/submitted');
      } else {
        _toast('Location saved.');
        context.pop();
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _toast(e.message);
    }
  }

  static double _round(double v) => double.parse(v.toStringAsFixed(6));

  @override
  Widget build(BuildContext context) {
    final tiles = ref.watch(mapTileUrlProvider);
    final hasPin = _initial != null || _touched;
    final canSave = widget.onboarding ? _touched || _initial != null : _touched;

    return Scaffold(
      appBar: AppBar(title: Text(widget.onboarding ? 'Pin your shop' : 'Map location')),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MapButton(icon: Icons.add_rounded, tooltip: 'Zoom in', onPressed: () => _zoom(1)),
          const SizedBox(height: 8),
          _MapButton(icon: Icons.remove_rounded, tooltip: 'Zoom out', onPressed: () => _zoom(-1)),
          const SizedBox(height: 12),
          FloatingActionButton(
            key: const Key('location-use-mine'),
            heroTag: 'my-location',
            tooltip: 'Use my location',
            onPressed: _locating ? null : _useMyLocation,
            child: _locating
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.6))
                : const Icon(Icons.my_location_rounded),
          ),
        ],
      ),
      bottomNavigationBar: _BottomPanel(
        center: _center,
        hasPin: hasPin,
        onboarding: widget.onboarding,
        locating: _locating,
        saving: _saving,
        onUseMyLocation: _useMyLocation,
        onSave: canSave ? _save : null,
        onSkip: () => context.go('/shop/${widget.shop.id}/submitted'),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _center.value,
              initialZoom: _initial != null ? 17 : 4.5,
              minZoom: 3,
              maxZoom: 19,
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
              onPositionChanged: (camera, hasGesture) {
                _center.value = camera.center;
                if (hasGesture && !_touched) setState(() => _touched = true);
              },
            ),
            children: [
              if (tiles != null) TileLayer(urlTemplate: tiles, userAgentPackageName: _userAgent, maxZoom: 19),
              SimpleAttributionLayer.singleLink(text: '© OpenStreetMap contributors'),
            ],
          ),
          const IgnorePointer(child: Center(child: _CenterPin())),
          if (widget.onboarding)
            Positioned(
              left: 12,
              right: 12,
              top: 12,
              child: Card(
                child: Padding(padding: EdgeInsets.all(14), child: OnboardingSteps(current: 2)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Pin whose tip sits exactly on the map centre, with a shadow dot under it.
class _CenterPin extends StatelessWidget {
  const _CenterPin();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 100,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 10,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: const BorderRadius.all(Radius.elliptical(10, 5)),
            ),
          ),
          const Positioned(
            top: 4,
            child: Icon(
              Icons.location_on_rounded,
              size: 50,
              color: AppColors.brand,
              shadows: [Shadow(color: Color(0x55000000), blurRadius: 8, offset: Offset(0, 3))],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({required this.icon, required this.tooltip, required this.onPressed});

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FloatingActionButton.small(
    heroTag: tooltip,
    tooltip: tooltip,
    backgroundColor: Colors.white,
    foregroundColor: AppColors.textPrimary,
    onPressed: onPressed,
    child: Icon(icon),
  );
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.center,
    required this.hasPin,
    required this.onboarding,
    required this.locating,
    required this.saving,
    required this.onUseMyLocation,
    required this.onSave,
    required this.onSkip,
  });

  final ValueListenable<LatLng> center;
  final bool hasPin;
  final bool onboarding;
  final bool locating;
  final bool saving;
  final VoidCallback onUseMyLocation;
  final VoidCallback? onSave;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFFEEF2FF), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.storefront_rounded, color: AppColors.brand, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasPin ? 'Move the map so the pin is on your shop' : 'Where is your shop?',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      if (hasPin)
                        ValueListenableBuilder(
                          valueListenable: center,
                          builder: (_, LatLng c, _) => Text(
                            '${c.latitude.toStringAsFixed(5)}, ${c.longitude.toStringAsFixed(5)}',
                            key: const Key('location-coords'),
                            style: theme.textTheme.bodySmall,
                          ),
                        )
                      else
                        Text(
                          "Stand at your shop and use your location, or zoom in and drag the map.",
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!hasPin)
              FilledButton.icon(
                onPressed: locating ? null : onUseMyLocation,
                icon: const Icon(Icons.my_location_rounded),
                label: Text(locating ? 'Finding you…' : 'Use my current location'),
              ),
            if (hasPin || onboarding)
              Padding(
                padding: EdgeInsets.only(top: hasPin ? 0 : 8),
                child: Row(
                  children: [
                    if (onboarding) ...[
                      TextButton(onPressed: saving ? null : onSkip, child: const Text('Skip')),
                      const SizedBox(width: 8),
                    ],
                    if (hasPin)
                      Expanded(
                        child: FilledButton(
                          key: const Key('location-save'),
                          onPressed: saving ? null : onSave,
                          child: saving
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white),
                                )
                              : Text(onboarding ? 'Save and finish' : 'Save location'),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
