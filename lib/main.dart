import 'package:event_ai/home_page.dart';
import 'package:event_ai/onboarding_screen.dart';
import 'package:event_ai/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  final prefs = await SharedPreferences.getInstance();
  final seenOnboarding = prefs.getBool('seen_onboarding') ?? false;
  runApp(MyApp(seenOnboarding: seenOnboarding));
}

class MyApp extends StatelessWidget {
  final bool seenOnboarding;
  const MyApp({required this.seenOnboarding, super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calendar AI App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: SplashRouter(seenOnboarding: seenOnboarding),
    );
  }
}

class SplashRouter extends StatelessWidget {
  final bool seenOnboarding;
  const SplashRouter({required this.seenOnboarding, super.key});

  @override
  Widget build(BuildContext context) {
    return SplashScreen(
      onFinish: () {
        if (seenOnboarding) {
          Navigator.of(
            context,
          ).pushReplacement(MaterialPageRoute(builder: (_) => HomePage()));
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => OnboardingScreen()),
          );
        }
      },
    );
  }
}
