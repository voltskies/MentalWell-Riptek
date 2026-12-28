import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'screens/onboarding_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MentalWell',
      theme: AppTheme.lightTheme,
      home: const OnboardingScreen(),
    );
  }
}
