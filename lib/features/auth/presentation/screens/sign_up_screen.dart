import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/laundry_logo.dart';
import '../../../../core/network/api_client.dart';
import '../../data/repositories/auth_repository.dart';
import '../widgets/phone_field.dart';
import 'otp_screen.dart';

/// Sign up (not in the original mockups — added so account creation works
/// from the login screen). Same visual language as step1 login.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  String? _nameError;
  String? _phoneError;
  String? _emailError;
  String? _passwordError;
  bool _obscure = true;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final phone = validateEgyptianPhone(_phone.text);
    final email = _email.text.trim();
    final emailOk = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);

    setState(() {
      _nameError = name.length < 3 ? 'Enter your full name' : null;
      _phoneError = phone == null ? 'Enter a valid Egyptian mobile number' : null;
      _emailError = emailOk ? null : 'Enter a valid email address';
      _passwordError = _password.text.length < 8
          ? 'Password must be at least 8 characters'
          : (_password.text != _confirm.text ? 'Passwords do not match' : null);
    });

    if (_nameError != null || _phoneError != null || _emailError != null || _passwordError != null) {
      return;
    }

    setState(() => _busy = true);
    try {
      await AuthRepository.instance.register(
        name: name,
        phone: '+20$phone',
        email: email,
        password: _password.text,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      if (!e.isNetworkError) {
        setState(() {
          if (e.message.toLowerCase().contains('phone')) {
            _phoneError = e.message;
          } else if (e.message.toLowerCase().contains('email')) {
            _emailError = e.message;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
        return;
      }
      // Server unreachable: fall through to the demo OTP flow.
    }
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtpScreen(phone: '+20$phone', isSignUp: true, userName: name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign Up', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            const Center(child: LaundryLogo(size: 72)),
            const SizedBox(height: 18),
            const Text(
              'Create Account',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            const SizedBox(height: 6),
            const Text(
              'Sign up to book your first pickup',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textGrey),
            ),
            const SizedBox(height: 26),
            _label('Full Name'),
            _field(
              _name,
              'e.g. Omar Mohamed',
              error: _nameError,
              icon: Icons.person_outline,
              onChanged: (_) => setState(() => _nameError = null),
            ),
            const SizedBox(height: 16),
            _label('Phone Number'),
            PhoneField(
              controller: _phone,
              errorText: _phoneError,
              onChanged: (_) => setState(() => _phoneError = null),
            ),
            const SizedBox(height: 16),
            _label('Email Address'),
            _field(
              _email,
              'you@example.com',
              error: _emailError,
              icon: Icons.mail_outline,
              type: TextInputType.emailAddress,
              onChanged: (_) => setState(() => _emailError = null),
            ),
            const SizedBox(height: 16),
            _label('Password'),
            _field(
              _password,
              'Minimum 8 characters',
              error: _passwordError,
              icon: Icons.lock_outline,
              obscure: _obscure,
              suffix: IconButton(
                icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
              onChanged: (_) => setState(() => _passwordError = null),
            ),
            const SizedBox(height: 16),
            _label('Confirm Password'),
            _field(
              _confirm,
              'Repeat your password',
              icon: Icons.lock_outline,
              obscure: _obscure,
              onChanged: (_) => setState(() => _passwordError = null),
            ),
            const SizedBox(height: 26),
            PrimaryButton(
              text: _busy ? 'Creating account...' : 'Create Account',
              onPressed: _busy ? null : _submit,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Already have an account? ', style: TextStyle(color: AppColors.textGrey)),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Sign in', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(color: AppColors.textGrey, fontSize: 13.5)),
      );

  Widget _field(
    TextEditingController controller,
    String hint, {
    String? error,
    IconData? icon,
    TextInputType type = TextInputType.text,
    bool obscure = false,
    Widget? suffix,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          keyboardType: type,
          obscureText: obscure,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon != null ? Icon(icon, color: AppColors.textGrey) : null,
            suffixIcon: suffix,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: error != null ? Colors.red : Colors.grey.shade300),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          ),
          onChanged: (v) => onChanged?.call(v),
        ),
        if (error != null) ...[
          const SizedBox(height: 6),
          Text(error, style: const TextStyle(color: Colors.red, fontSize: 12.5)),
        ],
      ],
    );
  }
}
