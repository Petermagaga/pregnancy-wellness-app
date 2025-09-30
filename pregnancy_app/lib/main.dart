import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// services
import 'services/notification_service.dart';

// screens
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/pregnancy_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/forum_screen.dart';
import 'screens/appointments_screen.dart';
import 'screens/faq_screen.dart';
import 'screens/nutrition_screen.dart';
import 'screens/health_screen.dart';
// providers
import 'providers/forum_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // initialize local notifications
  await NotificationService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ForumProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Health App',
      theme: ThemeData(primarySwatch: Colors.pink),

      // ✅ Centralized routes
      routes: {
        '/': (context) => const LoginScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/register': (context) => const RegisterScreen(),
        '/pregnancy': (context) => const PregnancyScreen(),
        '/journal': (context) => const JournalScreen(),
        '/forum': (context) => const ForumScreen(),
        '/appointments': (context) => const AppointmentsScreen(),
        '/faq':(context) => const FAQScreen(),
        '/nutrition':(context) =>const NutritionAdviceScreen(),
        '/health':(context) =>const HealthScreen(),
      },

      initialRoute: '/', // start at LoginScreen
    );
  }
}
