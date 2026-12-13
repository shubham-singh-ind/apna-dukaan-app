import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/widgets/feedback_views.dart';
import '../../../shared/widgets/skeleton.dart';
import '../application/shops_controller.dart';
import '../domain/catalog.dart';
import '../domain/shop.dart';
import 'widgets/onboarding_steps.dart';

/// Edit an existing shop ([shopId] set) or add a new one ([shopId] null).
/// Save is enabled only when something changed; leaving with unsaved changes asks first.
class ShopFormScreen extends ConsumerWidget {
  const ShopFormScreen({super.key, this.shopId});

  final String? shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
    final shop = shopId == null ? const AsyncData<Shop?>(null) : ref.watch(shopByIdProvider(shopId!));
    final title = shopId == null ? 'Add a shop' : 'Edit details';

    if (catalog.hasError || shop.hasError) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ErrorView(
          error: (catalog.error ?? shop.error)!,
          onRetry: () {
            ref.invalidate(catalogProvider);
            if (shop.hasError) ref.invalidate(myShopsProvider);
          },
        ),
      );
    }
    if (!catalog.hasValue || !shop.hasValue) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (var i = 0; i < 5; i++) ...const [Skeleton(height: 56, radius: 12), SizedBox(height: 14)],
          ],
        ),
      );
    }
    if (shopId != null && shop.value == null) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Shop not found',
          message: "This shop isn't in your account.",
        ),
      );
    }
    return _ShopForm(title: title, catalog: catalog.value!, shop: shop.value);
  }
}

class _ShopForm extends ConsumerStatefulWidget {
  const _ShopForm({required this.title, required this.catalog, this.shop});

  final String title;
  final Catalog catalog;
  final Shop? shop;

  @override
  ConsumerState<_ShopForm> createState() => _ShopFormState();
}

class _ShopFormState extends ConsumerState<_ShopForm> {
  final _formKey = GlobalKey<FormState>();
  late final ShopInput? _original = widget.shop == null ? null : ShopInput.fromShop(widget.shop!);

  late final _name = TextEditingController(text: widget.shop?.name);
  late final _address = TextEditingController(text: widget.shop?.address);
  late final _description = TextEditingController(text: widget.shop?.description);
  late final _phone = TextEditingController(text: widget.shop?.phone);
  late final _whatsapp = TextEditingController(text: widget.shop?.whatsapp);
  late final _hours = TextEditingController(text: widget.shop?.hours);
  late String? _categoryId = _validId(widget.shop?.category.id, widget.catalog.categories.map((c) => c.id));
  late String? _localityId = _validId(widget.shop?.locality.id, widget.catalog.localities.map((l) => l.id));

  bool _busy = false;
  String? _error;
  Map<String, String> _fieldErrors = const {};

  bool get _isCreate => widget.shop == null;

  static String? _validId(String? id, Iterable<String> ids) => ids.contains(id) ? id : null;

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _address, _description, _phone, _whatsapp, _hours]) {
      c.addListener(_onChanged);
    }
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    for (final c in [_name, _address, _description, _phone, _whatsapp, _hours]) {
      c.dispose();
    }
    super.dispose();
  }

  ShopInput get _input => ShopInput(
    name: _name.text.trim(),
    categoryId: _categoryId ?? '',
    localityId: _localityId ?? '',
    address: _address.text.trim(),
    description: _description.text,
    phone: _phone.text,
    whatsapp: _whatsapp.text,
    hours: _hours.text,
  );

  Map<String, dynamic> get _changes => _original == null ? _input.toJson() : _input.diff(_original);

  bool get _dirty {
    if (_isCreate) {
      return [_name, _address, _description, _phone, _whatsapp, _hours].any((c) => c.text.trim().isNotEmpty) ||
          _categoryId != null ||
          _localityId != null;
    }
    return _changes.isNotEmpty;
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _fieldErrors = const {};
    });
    if (!_formKey.currentState!.validate()) return;

    setState(() => _busy = true);
    final controller = ref.read(myShopsProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (_isCreate) {
        final shop = await controller.create(_input);
        if (!mounted) return;
        messenger.showSnackBar(const SnackBar(content: Text('Shop saved. Now add some photos.')));
        // Steps 2 and 3: photos → map location → "sent for review".
        context.go('/shop/${shop.id}/photos?onboarding=1');
      } else {
        final wasRejected = widget.shop!.status == ShopStatus.rejected;
        await controller.updateShop(widget.shop!.id, _changes);
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(content: Text(wasRejected ? 'Saved and sent for review again.' : 'Changes saved.')),
        );
        context.pop();
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message;
        _fieldErrors = e.fieldErrors;
      });
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text("Your changes haven't been saved."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep editing')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) context.pop();
  }

  String? _required(String? v, String message) => (v == null || v.trim().isEmpty) ? message : null;

  String? _phoneRule(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (!RegExp(r'^[\d\s+\-()]+$').hasMatch(v) || digits.length < 10 || digits.length > 13) {
      return 'Enter a valid mobile number';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final dirty = _dirty;
    return PopScope(
      canPop: !dirty || _busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: FilledButton(
              key: const Key('shop-form-save'),
              onPressed: (!dirty || _busy) ? null : _save,
              child: _busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white),
                    )
                  : Text(_isCreate ? 'Next: add photos' : 'Save changes'),
            ),
          ),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (_isCreate) ...[
                const SizedBox(height: 8),
                const OnboardingSteps(current: 0),
                const SizedBox(height: 16),
                const MessageBanner(
                  tone: BannerTone.info,
                  message: 'New shops are checked by the Apna Dukaan team before customers can see them.',
                ),
                const SizedBox(height: 16),
              ],
              if (widget.shop?.status == ShopStatus.rejected) ...[
                MessageBanner(message: 'Changes needed: ${widget.shop!.rejectedReason ?? ''}'),
                const SizedBox(height: 16),
              ],
              if (_error != null) ...[MessageBanner(message: _error!), const SizedBox(height: 16)],
              const _SectionLabel('Basics'),
              TextFormField(
                key: const Key('shop-name'),
                controller: _name,
                enabled: !_busy,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 120,
                decoration: const InputDecoration(labelText: 'Shop name', counterText: ''),
                forceErrorText: _fieldErrors['name'],
                validator: (v) => _required(v, 'Enter the shop name'),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                key: const Key('shop-category'),
                initialValue: _categoryId,
                isExpanded: true,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                decoration: const InputDecoration(labelText: 'Category'),
                items: [for (final c in widget.catalog.categories) DropdownMenuItem(value: c.id, child: Text(c.name))],
                onChanged: _busy ? null : (v) => setState(() => _categoryId = v),
                forceErrorText: _fieldErrors['categoryId'],
                validator: (v) => v == null ? 'Choose a category' : null,
              ),
              const SizedBox(height: 24),
              const _SectionLabel('Address'),
              TextFormField(
                key: const Key('shop-address'),
                controller: _address,
                enabled: !_busy,
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 3,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Shop address',
                  hintText: 'Shop no., building, street, landmark',
                  counterText: '',
                  alignLabelWithHint: true,
                ),
                forceErrorText: _fieldErrors['address'],
                validator: (v) => _required(v, 'Enter the address'),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                key: const Key('shop-locality'),
                initialValue: _localityId,
                isExpanded: true,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                decoration: const InputDecoration(labelText: 'Locality'),
                items: [
                  for (final l in widget.catalog.localities)
                    DropdownMenuItem(
                      value: l.id,
                      child: Text('${l.label}${l.pincode != null ? ' · ${l.pincode}' : ''}'),
                    ),
                ],
                onChanged: _busy ? null : (v) => setState(() => _localityId = v),
                forceErrorText: _fieldErrors['localityId'],
                validator: (v) => v == null ? 'Choose a locality' : null,
              ),
              const SizedBox(height: 24),
              const _SectionLabel('About your shop'),
              TextFormField(
                controller: _description,
                enabled: !_busy,
                textCapitalization: TextCapitalization.sentences,
                minLines: 4,
                maxLines: 8,
                maxLength: 1000,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'What do you sell? Any specialities, home delivery, brands…',
                  alignLabelWithHint: true,
                ),
                forceErrorText: _fieldErrors['description'],
              ),
              const SizedBox(height: 16),
              const _SectionLabel('Contact & hours'),
              TextFormField(
                controller: _phone,
                enabled: !_busy,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d\s+\-()]'))],
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Phone (optional)', prefixIcon: Icon(Icons.call_outlined)),
                forceErrorText: _fieldErrors['phone'],
                validator: _phoneRule,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _whatsapp,
                enabled: !_busy,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d\s+\-()]'))],
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'WhatsApp (optional)',
                  prefixIcon: Icon(Icons.chat_outlined),
                ),
                forceErrorText: _fieldErrors['whatsapp'],
                validator: _phoneRule,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _hours,
                enabled: !_busy,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: 'Opening hours (optional)',
                  hintText: 'e.g. Mon–Sat 9am–9pm, Sun closed',
                  prefixIcon: Icon(Icons.schedule_outlined),
                  counterText: '',
                ),
                forceErrorText: _fieldErrors['hours'],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10, left: 2),
    child: Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
        color: AppColors.textSecondary,
      ),
    ),
  );
}
