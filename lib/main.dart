import 'package:flutter/material.dart';

import 'services/session_service.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/foreman_signup_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/main_screen.dart';
import 'screens/foreman_service_screen.dart';
import 'screens/maps_screen.dart';
import 'screens/user_map_screen.dart';
import 'screens/foreman_dashboard_screen.dart';
import 'screens/service_charge_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/add_vehicle_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SessionService.init();
  runApp(const RoadSideAssistantApp());
}

class RoadSideAssistantApp extends StatelessWidget {
  const RoadSideAssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Road Side Assistant',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF1565C0),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          primary: const Color(0xFF1565C0),
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1565C0),
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1565C0),
            foregroundColor: Colors.white,
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/foreman_signup': (context) => const ForemanSignupScreen(),
        '/forgot_password': (context) => const ForgotPasswordScreen(),
        '/main': (context) => const MainScreen(),
        '/foreman_service': (context) => const ForemanServiceScreen(),
        '/maps': (context) => const MapsScreen(),
        '/user_map': (context) => const UserMapScreen(),
        '/foreman_dashboard': (context) => const ForemanDashboardScreen(),
        '/service_charge': (context) => const ServiceChargeScreen(),
        '/admin_dashboard': (context) => const AdminDashboardScreen(),
        '/add_vehicle': (context) => const AddVehicleScreen(),
      },
    );
  }
}
