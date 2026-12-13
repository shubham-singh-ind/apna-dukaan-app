import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../features/shops/domain/shop.dart';

/// A category's icon: the PNG uploaded in the admin (`iconUrl`), or a generic icon when there is none or
/// it fails to load. Icons are small (256 px), so the in-memory image cache is enough.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({super.key, required this.category, this.size = 24});

  final CategoryRef category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(Icons.category_outlined, size: size * 0.85, color: AppColors.brand.withValues(alpha: 0.7));
    final url = category.iconUrl;
    return SizedBox.square(
      dimension: size,
      child: url == null
          ? Center(child: fallback)
          : Image.network(
              url,
              key: Key('category-icon-${category.id}'),
              width: size,
              height: size,
              fit: BoxFit.contain,
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
              errorBuilder: (_, _, _) => Center(child: fallback),
            ),
    );
  }
}
