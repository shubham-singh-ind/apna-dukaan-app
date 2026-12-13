import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/feedback_views.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/data/auth_repository.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  ApiException? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final token = await ref.read(authRepositoryProvider).changePassword(_current.text, _next.text);
      await ref.read(sessionProvider.notifier).replaceToken(token);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.passwordChanged)));
      context.pop();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget field(TextEditingController c, String label, String? Function(String?) validator, {bool last = false}) =>
        TextFormField(
          controller: c,
          enabled: !_busy,
          obscureText: _obscure,
          textInputAction: last ? TextInputAction.done : TextInputAction.next,
          onFieldSubmitted: last ? (_) => _submit() : null,
          decoration: InputDecoration(labelText: label),
          validator: validator,
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.changePassword)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null) ...[MessageBanner(message: l.apiError(_error!)), const SizedBox(height: 16)],
            field(_current, l.currentPassword, (v) => (v == null || v.isEmpty) ? l.currentPasswordRequired : null),
            const SizedBox(height: 14),
            field(_next, l.newPassword, (v) => (v == null || v.length < 8) ? l.newPasswordRule : null),
            const SizedBox(height: 14),
            field(_confirm, l.confirmPassword, (v) => v != _next.text ? l.passwordsDontMatch : null, last: true),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: !_obscure,
              onChanged: (v) => setState(() => _obscure = !(v ?? false)),
              title: Text(l.showPasswords),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white),
                    )
                  : Text(l.changePassword),
            ),
          ],
        ),
      ),
    );
  }
}
