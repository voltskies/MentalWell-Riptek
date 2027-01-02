import 'package:material_ui/material_ui.dart';
import 'main_navigation.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MainNavigation()),
          );
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/mental_health_intro.png',
              fit: BoxFit.cover,
            ),
            Positioned(
              left: 24,
              top: 0,
              bottom: 0,
              right: 24,
              child: SafeArea(
                child: Align(
                  alignment: const Alignment(-0.15, 0.08),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'mental',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 72,
                          height: 0.82,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -4,
                        ),
                      ),
                      const Text(
                        'health.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 72,
                          height: 0.82,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -4,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'STOP SILENT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          height: 1,
                          fontWeight: FontWeight.w300,
                          letterSpacing: 0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 62,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}