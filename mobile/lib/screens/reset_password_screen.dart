import 'package:flutter/material.dart';

import '../core/api_exception.dart';
import '../services/api_service.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common.dart';

/// شاشة تعيين كلمة المرور الجديدة بعد التحقق من الرمز.
/// تُحدّث كلمة المرور في MySQL وتسمح بتسجيل الدخول فوراً.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    super.key,
    required this.email,
    required this.resetToken,
    required this.api,
  });

  final String email;
  final String resetToken;
  final ApiService api;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  bool _obscure = true;
  bool _loading = false;
  String? _error;
  bool _done = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);

    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    try {
      await widget.api.resetPassword(
        email: widget.email,
        resetToken: widget.resetToken,
        password: _password.text,
        passwordConfirmation: _confirm.text,
      );
      if (!mounted) return;
      setState(() => _done = true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_done) {
      return _SuccessView(
        onContinue: () => Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
        ),
        title: const Text(
          'Reset password',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text('Choose a new password', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  'Set a new password for ${widget.email}. You will sign in with it right away.',
                  style: const TextStyle(fontSize: 14, color: Color(0xFF6B7A76), height: 1.5),
                ),
                const SizedBox(height: 22),
                if (_error != null) ...<Widget>[
                  FormErrorBanner(message: _error!),
                  const SizedBox(height: 16),
                ],
                AppTextField(
                  controller: _password,
                  label: 'New password',
                  hint: 'At least 8 characters',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.newPassword],
                  suffix: IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    tooltip: _obscure ? 'Show password' : 'Hide password',
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  ),
                  validator: (String? value) {
                    final String v = value ?? '';
                    if (v.isEmpty) return 'Password is required';
                    if (v.length < 8) return 'Password must be at least 8 characters';
                    if (!RegExp(r'[A-Za-z]').hasMatch(v)) return 'Add at least one letter';
                    if (!RegExp(r'\d').hasMatch(v)) return 'Add at least one number';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _confirm,
                  label: 'Confirm password',
                  hint: 'Repeat the new password',
                  prefixIcon: Icons.lock_reset_outlined,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: (String? value) {
                    if ((value ?? '').isEmpty) return 'Please confirm your password';
                    if (value != _password.text) return 'Passwords do not match';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Reset Password',
                  loading: _loading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                height: 84,
                width: 84,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFFE4F2EE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, size: 42, color: Color(0xFF0E7C66)),
              ),
              const SizedBox(height: 24),
              Text(
                'Password updated',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 10),
              const Text(
                'Your password has been changed successfully. Sign in with your new password to continue.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7A76), height: 1.55),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: onContinue,
                child: const Text('Back to Sign In'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}