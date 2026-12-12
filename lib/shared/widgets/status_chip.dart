import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../features/shops/domain/shop.dart';

/// "Live" / "Pending review" / "Rejected" / "Hidden" pill for a shop.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.shop, this.dense = false});

  final Shop shop;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final (label, icon, fg, bg) = switch (shop) {
      Shop(status: ShopStatus.pending) => (
        'Pending review',
        Icons.schedule_rounded,
        AppColors.warning,
        AppColors.warningBg,
      ),
      Shop(status: ShopStatus.rejected) => (
        'Changes needed',
        Icons.error_outline_rounded,
        AppColors.danger,
        AppColors.dangerBg,
      ),
      Shop(isActive: false) => ('Hidden', Icons.visibility_off_outlined, AppColors.neutral, AppColors.neutralBg),
      _ => ('Live', Icons.check_circle_rounded, AppColors.success, AppColors.successBg),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 8 : 10, vertical: dense ? 3 : 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: dense ? 13 : 15, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(color: fg, fontSize: dense ? 11.5 : 12.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
