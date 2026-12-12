import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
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
  String? _error;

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
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Password changed. Other devices have been signed out.')));
      context.pop();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
      appBar: AppBar(title: const Text('Change password')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null) ...[MessageBanner(message: _error!), const SizedBox(height: 16)],
            field(_current, 'Current password', (v) => (v == null || v.isEmpty) ? 'Enter your current password' : null),
            const SizedBox(height: 14),
            field(_next, 'New password', (v) => (v == null || v.length < 8) ? 'Use at least 8 characters' : null),
            const SizedBox(height: 14),
            field(
              _confirm,
              'Confirm new password',
              (v) => v != _next.text ? "Passwords don't match" : null,
              last: true,
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: !_obscure,
              onChanged: (v) => setState(() => _obscure = !(v ?? false)),
              title: const Text('Show passwords'),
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
                  : const Text('Change password'),
            ),
          ],
        ),
      ),
    );
  }
}
