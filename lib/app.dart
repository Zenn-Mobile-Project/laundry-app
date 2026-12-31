import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/onboarding/presentation/screens/splash_screen.dart';

class LaundryOnDemandApp extends StatelessWidget {
  const LaundryOnDemandApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Laundry On Demand',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // TODO: switch to MaterialApp.router with core/router/app_router.dart (go_router).
      home: const SplashScreen(),
    );
  }
}
