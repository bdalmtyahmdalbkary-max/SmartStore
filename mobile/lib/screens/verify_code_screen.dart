import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/api_exception.dart';
import '../services/api_service.dart';
import '../widgets/common.dart';
import 'reset_password_screen.dart';

/// شاشة إدخال رمز التحقق: البريد، حقل الرمز، زر Verify، وخيار Resend Code.
class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({
    super.key,
    required this.email,
    required this.api,
    this.expiresInMinutes = 10,
  });

  final String email;
  final ApiService api;
  final int expiresInMinutes;

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  final TextEditingController _code = TextEditingController();
  final FocusNode _focus = FocusNode();

  bool _loading = false;
  bool _resending = false;
  String? _error;
  String? _info;
  int _resendCooldown = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _resendCooldown = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _resendCooldown--);
      if (_resendCooldown <= 0) timer.cancel();
    });
  }

  Future<void> _verify() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _info = null;
    });

    if (_code.text.trim().length < 6) {
      setState(() => _error = 'Enter the 6-digit code from your email.');
      return;
    }

    setState(() => _loading = true);
    try {
      final String resetToken = await widget.api.verifyResetCode(
        email: widget.email,
        code: _code.text.trim(),
      );

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ResetPasswordScreen(
            email: widget.email,
            resetToken: resetToken,
            api: widget.api,
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.errorFor('code') ?? error.message);
      _code.clear();
      _focus.requestFocus();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _error = null;
      _info = null;
    });

    try {
      await widget.api.requestPasswordResetCode(widget.email);
      if (!mounted) return;
      setState(() => _info = 'A new code has been sent to ${widget.email}.');
      _startCooldown();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canResend = _resendCooldown == 0 && !_resending && !_loading;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
        ),
        title: const Text('Verify code', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                height: 64,
                width: 64,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFFE4F2EE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.password_outlined, size: 28, color: Color(0xFF0E7C66)),
              ),
              const SizedBox(height: 22),
              Text('Check your email', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                'We sent a ${widget.expiresInMinutes}-minute verification code to',
                style: const TextStyle(fontSize: 14, color: Color(0xFF6B7A76), height: 1.5),
              ),
              const SizedBox(height: 4),
              Text(
                widget.email,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF101B18)),
              ),
              const SizedBox(height: 22),
              if (_error != null) ...<Widget>[
                FormErrorBanner(message: _error!),
                const SizedBox(height: 16),
              ],
              if (_info != null) ...<Widget>[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4F2EE),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF0E7C66).withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.check_circle_outline, size: 18, color: Color(0xFF0E7C66)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _info!,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF0A5C4C), height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              const Text(
                'Verification code',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _code,
                focusNode: _focus,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 6,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ],
                onSubmitted: (_) => _verify(),
                style: const TextStyle(
                  fontSize: 30,
                  letterSpacing: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF101B18),
                ),
                decoration: const InputDecoration(
                  counterText: '',
                  hintText: '000000',
                  hintStyle: TextStyle(
                    fontSize: 30,
                    letterSpacing: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFD6DBD7),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Verify',
                loading: _loading,
                onPressed: _verify,
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: canResend ? _resend : null,
                  child: Text(
                    _resendCooldown > 0
                        ? 'Resend code in ${_resendCooldown}s'
                        : (_resending ? 'Sending…' : 'Resend code'),
                    style: const TextStyle(fontSize: 13.5),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tip: while testing locally the code is emailed through your configured mail driver.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, color: Color(0xFF6B7A76), height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}