import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/shop.dart';

/// "Are you open right now?": two big Open / Closed buttons on the shop home.
/// The choice lasts until midnight (India time); after that, customers see a
/// guess from the weekly hours. [onSet] gets true / false, or null for "use my usual hours".
class OpenNowCard extends StatefulWidget {
  const OpenNowCard({super.key, required this.shop, required this.onSet, required this.onEditHours});

  final Shop shop;
  final Future<void> Function(bool? open) onSet;
  final VoidCallback onEditHours;

  @override
  State<OpenNowCard> createState() => _OpenNowCardState();
}

class _OpenNowCardState extends State<OpenNowCard> {
  bool? _pending; // the value being saved, for an instant visual response
  bool _busy = false;

  Future<void> _set(bool? open) async {
    if (_busy || open == widget.shop.openNow) return;
    HapticFeedback.selectionClick();
    setState(() {
      _busy = true;
      _pending = open;
    });
    try {
      await widget.onSet(open);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _pending = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shop = widget.shop;
    final selected = _busy ? _pending : shop.openNow;
    final status = shop.openStatus;
    final l = context.l10n;

    final title = switch (selected) {
      true => l.openNowTitleOpen,
      false => l.openNowTitleClosed,
      null => l.openNowTitleAsk,
    };
    final customersSee = status == null ? null : l.statusLine(status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(selected == null ? l.openNowHintAsk : l.openNowHintSet, style: theme.textTheme.bodySmall),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _StateButton(
                    key: const Key('open-now-open'),
                    label: l.open,
                    icon: Icons.storefront_rounded,
                    color: AppColors.success,
                    selected: selected == true,
                    busy: _busy && _pending == true,
                    onTap: () => _set(true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StateButton(
                    key: const Key('open-now-closed'),
                    label: l.closed,
                    icon: Icons.door_front_door_outlined,
                    color: AppColors.danger,
                    selected: selected == false,
                    busy: _busy && _pending == false,
                    onTap: () => _set(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: AppColors.neutralBg, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Icon(Icons.visibility_outlined, size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: customersSee != null
                        ? Text.rich(
                            TextSpan(
                              text: l.customersSee,
                              children: [
                                TextSpan(
                                  text: customersSee,
                                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                                ),
                              ],
                            ),
                            key: const Key('open-now-customers-see'),
                            style: theme.textTheme.bodySmall,
                          )
                        : Text(l.customersSeeNothing, style: theme.textTheme.bodySmall),
                  ),
                ],
              ),
            ),
            Wrap(
              spacing: 4,
              children: [
                if (shop.openNow != null && !_busy)
                  TextButton(onPressed: () => _set(null), child: Text(l.useUsualHours)),
                TextButton(
                  onPressed: widget.onEditHours,
                  child: Text(shop.weeklyHours == null ? l.addOpeningHours : l.editOpeningHours),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StateButton extends StatelessWidget {
  const _StateButton({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.busy,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? color : Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: selected ? color : AppColors.border, width: 1.5),
            ),
            alignment: Alignment.center,
            child: busy
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.4, color: selected ? Colors.white : color),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, color: selected ? Colors.white : color, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: selected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
