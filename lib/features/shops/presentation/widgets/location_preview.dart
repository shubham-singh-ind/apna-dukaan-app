import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../location_picker_screen.dart' show mapTileUrlProvider;

/// Small, non-interactive map showing a shop's pin (shop home card).
class LocationPreview extends ConsumerWidget {
  const LocationPreview({super.key, required this.lat, required this.lng, this.height = 140});

  final double lat;
  final double lng;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tiles = ref.watch(mapTileUrlProvider);
    final point = LatLng(lat, lng);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: height,
        child: IgnorePointer(
          child: ColoredBox(
            color: const Color(0xFFE5E7EB),
            child: FlutterMap(
              options: MapOptions(
                initialCenter: point,
                initialZoom: 16,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
              ),
              children: [
                if (tiles != null) TileLayer(urlTemplate: tiles, userAgentPackageName: 'store.apnadukaan.app'),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: point,
                      width: 40,
                      height: 40,
                      alignment: Alignment.topCenter,
                      child: const Icon(Icons.location_on_rounded, color: AppColors.brand, size: 40),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
