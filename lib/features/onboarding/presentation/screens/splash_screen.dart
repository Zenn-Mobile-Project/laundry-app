import 'package:flutter/material.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/laundry_illustration.dart';
import '../../../../core/widgets/laundry_logo.dart';
import 'onboarding_screen.dart';

/// Step 1 - Splash: "Laundry On Demand - Fresh Clothes. More Time." + Get Started
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 48),
              const LaundryLogo(size: 105),
              const SizedBox(height: 14),
              const Text(
                'Laundry',
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Color(0xFF1A2E2E)),
              ),
              const Text(
                'On Demand',
                style: TextStyle(fontSize: 22, color: Color(0xFF1A2E2E)),
              ),
              const SizedBox(height: 12),
              const Text('Fresh Clothes. More Time.', style: TextStyle(color: Color(0xFF6B7A7A), fontSize: 15)),
              const Spacer(),
              // Basket of folded towels with washing machine + plant (mockup photo, as vector art)
              const Expanded(
                flex: 2,
                child: Stack(
                  children: [
                    Positioned.fill(child: LaundryArt(kind: LaundryArtKind.basketTowels)),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 30,
            child: PrimaryButton(
              text: 'Get Started',
              icon: Icons.arrow_forward,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
