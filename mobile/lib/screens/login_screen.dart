import 'package:flutter/material.dart';

import '../core/api_exception.dart';
import '../services/api_service.dart';
import '../state/auth_controller.dart';
import '../widgets/app_logo.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common.dart';
import 'forgot_password_screen.dart';
import 'signup_screen.dart';

/// تسجيل الدخول عبر Laravel: بريد + كلمة مرور + إظهار/إخفاء،
/// مع روابط Forgot Password وCreate Account.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth, required this.api});

  final AuthController auth;
  final ApiService api;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool _obscure = true;
  bool _loading = false;
  String? _formError;
  String? _emailServerError;
  String? _passwordServerError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _formError = null;
      _emailServerError = null;
      _passwordServerError = null;
    });

    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    try {
      await widget.auth.login(
        email: _email.text.trim(),
        password: _password.text,
      );
      // التنقل يتم تلقائياً من الجذر عند تغيّر حالة المصادقة.
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _emailServerError = error.errorFor('email');
        _passwordServerError = error.errorFor('password');
        _formError = _emailServerError == null && _passwordServerError == null ? error.message : null;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: 18),
                const Center(child: AppLogo(size: 68)),
                const SizedBox(height: 26),
                Text(
                  'Welcome back',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 26),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Sign in to keep your favorites and profile in sync.',
                  style: TextStyle(fontSize: 14, color: Color(0xFF6B7A76), height: 1.45),
                ),
                const SizedBox(height: 24),
                if (_formError != null) ...<Widget>[
                  FormErrorBanner(message: _formError!),
                  const SizedBox(height: 16),
                ],
                AppTextField(
                  controller: _email,
                  label: 'Email',
                  hint: 'you@example.com',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.alternate_email,
                  textInputAction: TextInputAction.next,
                  errorText: _emailServerError,
                  autofillHints: const <String>[AutofillHints.email],
                  validator: (String? value) {
                    final String v = (value ?? '').trim();
                    if (v.isEmpty) return 'Email is required';
                    if (!RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(v)) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _password,
                  label: 'Password',
                  hint: 'Enter your password',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  errorText: _passwordServerError,
                  autofillHints: const <String>[AutofillHints.password],
                  onSubmitted: (_) => _submit(),
                  suffix: IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    tooltip: _obscure ? 'Show password' : 'Hide password',
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  ),
                  validator: (String? value) {
                    if ((value ?? '').isEmpty) return 'Password is required';
                    return null;
                  },
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: _loading
                        ? null
                        : () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ForgotPasswordScreen(
                                  auth: widget.auth,
                                  api: widget.api,
                                ),
                              ),
                            );
                          },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Forgot password?', style: TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: 'Sign In',
                  loading: _loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Text(
                      "Don't have an account?",
                      style: TextStyle(fontSize: 13.5, color: Color(0xFF6B7A76)),
                    ),
                    TextButton(
                      onPressed: _loading
                          ? null
                          : () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => SignupScreen(auth: widget.auth),
                                ),
                              );
                            },
                      child: const Text('Create Account', style: TextStyle(fontSize: 13.5)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}