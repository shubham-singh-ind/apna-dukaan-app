import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Rounded brand mark (storefront on the indigo gradient).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 64, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: onDark ? null : AppColors.brandGradient,
        color: onDark ? Colors.white.withValues(alpha: 0.16) : null,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: onDark ? Border.all(color: Colors.white.withValues(alpha: 0.3)) : null,
        boxShadow: onDark
            ? null
            : [BoxShadow(color: AppColors.brand.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10))],
      ),
      child: Icon(Icons.storefront_rounded, color: Colors.white, size: size * 0.52),
    );
  }
}
