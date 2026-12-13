import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/network/api_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/feedback_views.dart';
import '../application/shops_controller.dart';
import '../domain/shop.dart';
import 'widgets/onboarding_steps.dart';

/// Weekly opening hours + a free-text timing note. Customers see "Likely open /
/// closed" from these when the owner hasn't tapped Open or Closed today.
class OpeningHoursScreen extends ConsumerWidget {
  const OpeningHoursScreen({super.key, required this.shopId});

  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(shopByIdProvider(shopId));
    final l = context.l10n;
    return switch (shop) {
      AsyncValue(:final value?) => _HoursEditor(shop: value),
      AsyncValue(hasValue: true) => Scaffold(
        appBar: AppBar(title: Text(l.openingHours)),
        body: EmptyState(icon: Icons.search_off_rounded, title: l.shopNotFound, message: l.shopNotInAccount),
      ),
      AsyncValue(:final error?) => Scaffold(
        appBar: AppBar(title: Text(l.openingHours)),
        body: ErrorView(error: error, onRetry: () => ref.invalidate(myShopsProvider)),
      ),
      _ => Scaffold(
        appBar: AppBar(title: Text(l.openingHours)),
        body: const SizedBox.shrink(),
      ),
    };
  }
}

class _HoursEditor extends ConsumerStatefulWidget {
  const _HoursEditor({required this.shop});
  final Shop shop;

  @override
  ConsumerState<_HoursEditor> createState() => _HoursEditorState();
}

class _HoursEditorState extends ConsumerState<_HoursEditor> {
  late final bool _isNew = widget.shop.weeklyHours == null;
  late WeeklyHours _hours = widget.shop.weeklyHours ?? WeeklyHours.starter;
  late final _note = TextEditingController(text: widget.shop.hours)..addListener(() => setState(() {}));
  bool _saving = false;

  /// An ApiException or an HoursProblem; shown with [_errorText].
  Object? _error;

  String _errorText(AppLocalizations l) => switch (_error) {
    final ApiException e => l.apiError(e),
    final HoursProblem p => l.hoursProblem(p),
    _ => l.errorGeneric,
  };

  bool get _dirty =>
      _isNew || _hours != widget.shop.weeklyHours || _note.text.trim() != (widget.shop.hours ?? '').trim();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _set(WeeklyHours next) => setState(() {
    _hours = next;
    _error = null;
  });

  Future<void> _pickTime(String day, int slot, bool isClose) async {
    final current = _hours[day][slot];
    final value = isClose ? current.close : current.open;
    final m = WeeklyHours.minutes(value) % (24 * 60);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60),
      helpText: isClose ? context.l10n.closesAt : context.l10n.opensAt,
    );
    if (picked == null) return;
    var t = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    if (isClose && t == '00:00') t = '24:00'; // closing at midnight
    final slots = [..._hours[day]];
    slots[slot] = isClose ? (open: current.open, close: t) : (open: t, close: current.close);
    _set(_hours.withDay(day, slots));
  }

  Future<void> _save({bool remove = false}) async {
    final problem = remove ? null : _hours.validate();
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(myShopsProvider.notifier).setHours(widget.shop.id, remove ? null : _hours, _note.text);
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      final l = context.l10n;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(remove ? l.hoursRemoved : l.hoursSaved)));
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e;
      });
    }
  }

  Future<bool> _confirmDiscard() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.discardChangesTitle),
          content: Text(context.l10n.hoursDiscardBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.keepEditing)),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: Text(context.l10n.discard),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dirty = _dirty;
    final l = context.l10n;
    return PopScope(
      canPop: !dirty || _saving,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop && await _confirmDiscard() && context.mounted) context.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.openingHours),
          actions: [
            if (!_isNew)
              PopupMenuButton<String>(
                onSelected: (_) => _save(remove: true),
                itemBuilder: (_) => [PopupMenuItem(value: 'remove', child: Text(l.removeWeeklyHours))],
              ),
          ],
        ),
        bottomNavigationBar: OnboardingBar(
          primaryKey: const Key('hours-save'),
          primaryLabel: l.saveHours,
          busy: _saving,
          onPrimary: dirty ? _save : null,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            MessageBanner(
              tone: BannerTone.info,
              icon: Icons.storefront_outlined,
              message: _isNew ? l.hoursBannerNew : l.hoursBannerInfo,
            ),
            if (_error != null) ...[const SizedBox(height: 12), MessageBanner(message: _errorText(l))],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.copy_all_rounded, size: 18),
                  label: Text(l.sameAsMonday),
                  onPressed: () => _set(WeeklyHours({for (final d in WeeklyHours.dayKeys) d: _hours['mon']})),
                ),
                ActionChip(
                  avatar: const Icon(Icons.all_inclusive_rounded, size: 18),
                  label: Text(l.open24Hours),
                  onPressed: () => _set(
                    WeeklyHours({
                      for (final d in WeeklyHours.dayKeys) d: const [(open: '00:00', close: '24:00')],
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < WeeklyHours.dayKeys.length; i++) _dayCard(i),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l.timingNoteLabel,
                hintText: l.timingNoteHint,
                prefixIcon: const Icon(Icons.notes_rounded),
              ),
            ),
            Text(l.indiaTimeNote, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _dayCard(int i) {
    final day = WeeklyHours.dayKeys[i];
    final slots = _hours[day];
    final open = slots.isNotEmpty;
    final l = context.l10n;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 8, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.dayName(i),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: open ? AppColors.textPrimary : AppColors.textSecondary,
                    ),
                  ),
                ),
                Text(
                  open ? l.open : l.closed,
                  style: TextStyle(
                    color: open ? AppColors.success : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Switch(
                  key: Key('hours-$day-switch'),
                  value: open,
                  onChanged: (v) => _set(_hours.withDay(day, v ? const [(open: '09:00', close: '21:00')] : const [])),
                ),
              ],
            ),
            for (var s = 0; s < slots.length; s++)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: _TimeButton(
                        key: Key('hours-$day-$s-open'),
                        label: l.time(slots[s].open),
                        onTap: () => _pickTime(day, s, false),
                      ),
                    ),
                    Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: Text(l.timeRangeTo)),
                    Expanded(
                      child: _TimeButton(
                        key: Key('hours-$day-$s-close'),
                        label: l.time(slots[s].close),
                        onTap: () => _pickTime(day, s, true),
                      ),
                    ),
                    // Same 48 px slot in both rows, so the time buttons line up.
                    SizedBox(
                      width: 48,
                      child: s == 1
                          ? IconButton(
                              tooltip: l.removeBreak,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () =>
                                  _set(_hours.withDay(day, [(open: slots[0].open, close: slots[1].close)])),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            if (slots.length == 1)
              TextButton.icon(
                onPressed: () => _set(
                  _hours.withDay(day, [(open: slots[0].open, close: '13:00'), (open: '16:00', close: slots[0].close)]),
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l.addBreak),
              ),
          ],
        ),
      ),
    );
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
  );
}
