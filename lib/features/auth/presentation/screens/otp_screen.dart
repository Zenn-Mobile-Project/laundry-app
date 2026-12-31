import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/auth_session.dart';
import '../../../../core/network/api_client.dart';
import '../../data/repositories/auth_repository.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../main/presentation/screens/main_shell.dart';

/// Demo OTP verification (no SMS provider wired yet).
/// Any 6 boxes must match the demo code shown on screen.
class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.phone,
    this.isSignUp = false,
    this.userName,
  });

  final String phone;
  final bool isSignUp;
  final String? userName;

  static const demoCode = '123456';

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _focusNodes) {
      n.dispose();
    }
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _controllers.map((c) => c.text).join();
    if (code.length < 6) {
      setState(() => _error = 'Please enter the 6-digit code');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AuthRepository.instance.verifyOtp(widget.phone, code);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isNetworkError) {
        // Offline demo fallback: accept the demo code locally.
        if (code == OtpScreen.demoCode) {
          AuthSession.userName = widget.userName;
          AuthSession.userPhone = widget.phone;
        } else {
          setState(() {
            _busy = false;
            _error = 'Incorrect code. Hint: use ${OtpScreen.demoCode} for this demo.';
          });
          return;
        }
      } else {
        setState(() {
          _busy = false;
          _error = e.message;
        });
        return;
      }
    }
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Phone', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          children: [
            const Center(
              child: CircleAvatar(
                radius: 36,
                backgroundColor: Color(0xFFE6F2F1),
                child: Icon(Icons.pin_outlined, color: AppColors.primary, size: 34),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.isSignUp ? 'Verify your account' : 'Enter Verification Code',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            const SizedBox(height: 8),
            Text(
              'We sent a 6-digit code to ${widget.phone}'
              '${widget.userName != null ? '\nWelcome, ${widget.userName}!' : ''}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textGrey, height: 1.4),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFE6F2F1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Demo build — code: 123456',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (i) {
                return SizedBox(
                  width: 46,
                  height: 58,
                  child: TextField(
                    controller: _controllers[i],
                    focusNode: _focusNodes[i],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(1),
                    ],
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: _error != null ? Colors.red : Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
                      ),
                    ),
                    onChanged: (v) {
                      setState(() => _error = null);
                      if (v.isNotEmpty && i < 5) {
                        _focusNodes[i + 1].requestFocus();
                      } else if (v.isEmpty && i > 0) {
                        _focusNodes[i - 1].requestFocus();
                      }
                    },
                  ),
                );
              }),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 28),
            PrimaryButton(
              text: _busy ? 'Verifying...' : 'Verify',
              onPressed: _busy ? null : _verify,
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Didn't receive it? ", style: TextStyle(color: AppColors.textGrey)),
                TextButton(
                  onPressed: () {
                    for (final c in _controllers) {
                      c.clear();
                    }
                    _focusNodes.first.requestFocus();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('New code sent (demo: 123456)')),
                    );
                  },
                  child: const Text('Resend code', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
