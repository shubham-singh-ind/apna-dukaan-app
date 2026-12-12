import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Shop photo with a branded placeholder when there's no photo or it fails.
class ShopImage extends StatelessWidget {
  const ShopImage({super.key, required this.url, this.radius = 12, this.iconSize = 28});

  final String? url;
  final double radius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFEEF2FF), Color(0xFFE0E7FF)])),
      alignment: Alignment.center,
      child: Icon(Icons.storefront_rounded, size: iconSize, color: AppColors.brand.withValues(alpha: 0.55)),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url == null
          ? placeholder
          : CachedNetworkImage(
              imageUrl: url!,
              fit: BoxFit.cover,
              fadeInDuration: const Duration(milliseconds: 200),
              placeholder: (_, _) => placeholder,
              errorWidget: (_, _, _) => placeholder,
            ),
    );
  }
}
