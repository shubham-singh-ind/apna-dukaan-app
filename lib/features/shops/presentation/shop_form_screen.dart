import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/network/api_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/category_icon.dart';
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
    final l = context.l10n;
    final title = shopId == null ? l.addAShop : l.editDetails;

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
        body: EmptyState(icon: Icons.search_off_rounded, title: l.shopNotFound, message: l.shopNotInAccount),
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
  late String? _categoryId = _validId(widget.shop?.category.id, widget.catalog.categories.map((c) => c.id));
  late String? _localityId = _validId(widget.shop?.locality.id, widget.catalog.localities.map((l) => l.id));

  bool _busy = false;
  ApiException? _error;
  Map<String, String> _fieldErrors = const {};

  bool get _isCreate => widget.shop == null;

  static String? _validId(String? id, Iterable<String> ids) => ids.contains(id) ? id : null;

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _address, _description, _phone, _whatsapp]) {
      c.addListener(_onChanged);
    }
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    for (final c in [_name, _address, _description, _phone, _whatsapp]) {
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
  );

  Map<String, dynamic> get _changes => _original == null ? _input.toJson() : _input.diff(_original);

  bool get _dirty {
    if (_isCreate) {
      return [_name, _address, _description, _phone, _whatsapp].any((c) => c.text.trim().isNotEmpty) ||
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
    final l = context.l10n;
    try {
      if (_isCreate) {
        final shop = await controller.create(_input);
        if (!mounted) return;
        messenger.showSnackBar(SnackBar(content: Text(l.shopSavedAddPhotos)));
        // Steps 2 and 3: photos → map location → "sent for review".
        context.go('/shop/${shop.id}/photos?onboarding=1');
      } else {
        final wasRejected = widget.shop!.status == ShopStatus.rejected;
        await controller.updateShop(widget.shop!.id, _changes);
        if (!mounted) return;
        messenger.showSnackBar(SnackBar(content: Text(wasRejected ? l.savedResubmitted : l.changesSaved)));
        context.pop();
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e;
        _fieldErrors = e.fieldErrors;
      });
    }
  }

  Future<void> _confirmDiscard() async {
    final l = context.l10n;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.discardChangesTitle),
        content: Text(l.discardChangesBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.keepEditing)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: Text(l.discard),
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
      return context.l10n.phoneInvalid;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final dirty = _dirty;
    final l = context.l10n;
    String? serverError(String field) => _fieldErrors[field] == null ? null : l.serverText(_fieldErrors[field]!);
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
                  : Text(_isCreate ? l.nextAddPhotos : l.saveChanges),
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
                MessageBanner(tone: BannerTone.info, message: l.newShopReviewNote),
                const SizedBox(height: 16),
              ],
              if (widget.shop?.status == ShopStatus.rejected) ...[
                MessageBanner(message: l.changesNeededReason(widget.shop!.rejectedReason ?? '')),
                const SizedBox(height: 16),
              ],
              if (_error != null) ...[MessageBanner(message: l.apiError(_error!)), const SizedBox(height: 16)],
              _SectionLabel(l.sectionBasics),
              TextFormField(
                key: const Key('shop-name'),
                controller: _name,
                enabled: !_busy,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 120,
                decoration: InputDecoration(labelText: l.shopName, counterText: ''),
                forceErrorText: serverError('name'),
                validator: (v) => _required(v, l.shopNameRequired),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                key: const Key('shop-category'),
                initialValue: _categoryId,
                isExpanded: true,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                decoration: InputDecoration(labelText: l.category),
                items: [
                  for (final c in widget.catalog.categories)
                    DropdownMenuItem(
                      value: c.id,
                      child: Row(
                        children: [
                          CategoryIcon(category: c),
                          const SizedBox(width: 12),
                          Expanded(child: Text(c.name, overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                    ),
                ],
                onChanged: _busy ? null : (v) => setState(() => _categoryId = v),
                forceErrorText: serverError('categoryId'),
                validator: (v) => v == null ? l.chooseCategory : null,
              ),
              const SizedBox(height: 24),
              _SectionLabel(l.address),
              TextFormField(
                key: const Key('shop-address'),
                controller: _address,
                enabled: !_busy,
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 3,
                maxLength: 500,
                decoration: InputDecoration(
                  labelText: l.shopAddress,
                  hintText: l.shopAddressHint,
                  counterText: '',
                  alignLabelWithHint: true,
                ),
                forceErrorText: serverError('address'),
                validator: (v) => _required(v, l.addressRequired),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                key: const Key('shop-locality'),
                initialValue: _localityId,
                isExpanded: true,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                decoration: InputDecoration(labelText: l.locality),
                items: [
                  for (final l in widget.catalog.localities)
                    DropdownMenuItem(
                      value: l.id,
                      child: Text('${l.label}${l.pincode != null ? ' · ${l.pincode}' : ''}'),
                    ),
                ],
                onChanged: _busy ? null : (v) => setState(() => _localityId = v),
                forceErrorText: serverError('localityId'),
                validator: (v) => v == null ? l.chooseLocality : null,
              ),
              const SizedBox(height: 24),
              _SectionLabel(l.sectionAbout),
              TextFormField(
                controller: _description,
                enabled: !_busy,
                textCapitalization: TextCapitalization.sentences,
                minLines: 4,
                maxLines: 8,
                maxLength: 1000,
                decoration: InputDecoration(
                  labelText: l.description,
                  hintText: l.descriptionHint,
                  alignLabelWithHint: true,
                ),
                forceErrorText: serverError('description'),
              ),
              const SizedBox(height: 16),
              _SectionLabel(l.contact),
              TextFormField(
                controller: _phone,
                enabled: !_busy,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d\s+\-()]'))],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l.phoneOptional, prefixIcon: const Icon(Icons.call_outlined)),
                forceErrorText: serverError('phone'),
                validator: _phoneRule,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _whatsapp,
                enabled: !_busy,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d\s+\-()]'))],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l.whatsappOptional, prefixIcon: const Icon(Icons.chat_outlined)),
                forceErrorText: serverError('whatsapp'),
                validator: _phoneRule,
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
