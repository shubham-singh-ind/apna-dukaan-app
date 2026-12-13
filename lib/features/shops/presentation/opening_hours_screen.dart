import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/network/api_exception.dart';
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
    return switch (shop) {
      AsyncValue(:final value?) => _HoursEditor(shop: value),
      AsyncValue(hasValue: true) => Scaffold(
        appBar: AppBar(title: const Text('Opening hours')),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Shop not found',
          message: "This shop isn't in your account.",
        ),
      ),
      AsyncValue(:final error?) => Scaffold(
        appBar: AppBar(title: const Text('Opening hours')),
        body: ErrorView(error: error, onRetry: () => ref.invalidate(myShopsProvider)),
      ),
      _ => Scaffold(
        appBar: AppBar(title: const Text('Opening hours')),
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
  String? _error;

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
      helpText: isClose ? 'Closes at' : 'Opens at',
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(remove ? 'Weekly hours removed.' : 'Opening hours saved.')));
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.message;
      });
    }
  }

  Future<bool> _confirmDiscard() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text("Your opening hours haven't been saved."),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep editing')),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: const Text('Discard'),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dirty = _dirty;
    return PopScope(
      canPop: !dirty || _saving,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop && await _confirmDiscard() && context.mounted) context.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Opening hours'),
          actions: [
            if (!_isNew)
              PopupMenuButton<String>(
                onSelected: (_) => _save(remove: true),
                itemBuilder: (_) => const [PopupMenuItem(value: 'remove', child: Text('Remove weekly hours'))],
              ),
          ],
        ),
        bottomNavigationBar: OnboardingBar(
          primaryKey: const Key('hours-save'),
          primaryLabel: 'Save hours',
          busy: _saving,
          onPrimary: dirty ? _save : null,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            MessageBanner(
              tone: BannerTone.info,
              icon: Icons.storefront_outlined,
              message: _isNew
                  ? "We've filled in common hours. Change them to match your shop, then save."
                  : 'Customers see "Likely open" or "Likely closed" from these hours, unless you tap Open or Closed '
                        'on your shop page that day.',
            ),
            if (_error != null) ...[const SizedBox(height: 12), MessageBanner(message: _error!)],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.copy_all_rounded, size: 18),
                  label: const Text('Same as Monday every day'),
                  onPressed: () => _set(WeeklyHours({for (final d in WeeklyHours.dayKeys) d: _hours['mon']})),
                ),
                ActionChip(
                  avatar: const Icon(Icons.all_inclusive_rounded, size: 18),
                  label: const Text('Open 24 hours'),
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
              decoration: const InputDecoration(
                labelText: 'Timing note (optional)',
                hintText: 'e.g. Lunch break 2–3 pm, closed on festivals',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            Text(
              'All times are India time.',
              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dayCard(int i) {
    final day = WeeklyHours.dayKeys[i];
    final slots = _hours[day];
    final open = slots.isNotEmpty;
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
                    WeeklyHours.dayNames[i],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: open ? AppColors.textPrimary : AppColors.textSecondary,
                    ),
                  ),
                ),
                Text(
                  open ? 'Open' : 'Closed',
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
                        label: WeeklyHours.formatTime(slots[s].open),
                        onTap: () => _pickTime(day, s, false),
                      ),
                    ),
                    const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text('to')),
                    Expanded(
                      child: _TimeButton(
                        key: Key('hours-$day-$s-close'),
                        label: WeeklyHours.formatTime(slots[s].close),
                        onTap: () => _pickTime(day, s, true),
                      ),
                    ),
                    if (s == 1)
                      IconButton(
                        tooltip: 'Remove break',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => _set(_hours.withDay(day, [(open: slots[0].open, close: slots[1].close)])),
                      )
                    else
                      const SizedBox(width: 48), // keeps both rows' buttons the same width
                  ],
                ),
              ),
            if (slots.length == 1)
              TextButton.icon(
                onPressed: () => _set(
                  _hours.withDay(day, [(open: slots[0].open, close: '13:00'), (open: '16:00', close: slots[0].close)]),
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add a break'),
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
