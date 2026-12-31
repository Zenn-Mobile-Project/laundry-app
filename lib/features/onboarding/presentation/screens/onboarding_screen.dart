import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/service_image.dart';
import '../../../auth/presentation/screens/login_screen.dart';

/// Step 1 - Onboarding: "Laundry Day, Made Easy." + Next / Skip
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  void _goLogin(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final imageHeight = (constraints.maxHeight * 0.30).clamp(140.0, 260.0);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: TextButton(
                        onPressed: () => _goLogin(context),
                        child: const Text('Skip', style: TextStyle(color: AppColors.textDark, fontSize: 16)),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ServiceImage(icon: Icons.layers, color: const Color(0xFF7FB3C8), height: imageHeight),
                  ),
                  const SizedBox(height: 24),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'Laundry Day,\nMade Easy.',
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textDark, height: 1.15),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'We pick up, clean and deliver your clothes right to your door.',
                      style: TextStyle(color: AppColors.textGrey, fontSize: 16, height: 1.35),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        _feature(Icons.local_shipping, 'Pick Up\nat Your Door'),
                        _divider(),
                        _feature(Icons.local_laundry_service, 'Professional\nCleaning'),
                        _divider(),
                        _feature(Icons.home_work, 'Fast\nDelivery'),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(height: 26),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _dot(true),
                      _dot(false),
                      _dot(false),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: PrimaryButton(text: 'Next', icon: Icons.arrow_forward, onPressed: () => _goLogin(context)),
                  ),
                  const SizedBox(height: 28),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _feature(IconData icon, String label) => Expanded(
        child: Column(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: const Color(0xFFE6F2F1),
              child: Icon(icon, color: AppColors.primary, size: 26),
            ),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: AppColors.textDark)),
          ],
        ),
      );

  Widget _divider() => Container(width: 1, height: 46, color: Colors.grey.shade300);

  Widget _dot(bool active) => Container(
        width: 9,
        height: 9,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? AppColors.primary : Colors.grey.shade300,
        ),
      );
}
