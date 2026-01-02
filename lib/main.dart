// lib/main.dart

import 'package:flutter/material.dart';
import 'package:docpro/services/auth_service.dart';
import 'package:docpro/login_page.dart';
import 'package:docpro/profile_setup_page.dart';
import 'package:docpro/home_page.dart';
import 'package:docpro/profile.dart';
import 'package:docpro/auth_wrapper.dart';

void main() async {
  // We still need to initialize everything just like before.
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.instance.init();

  // No longer need to get the route here.
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DocPro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),

      // --- THIS IS THE KEY CHANGE ---
      // We set AuthWrapper as the home. It will handle all redirection logic.
      // We remove the 'initialRoute' property.
      home: const AuthWrapper(),

      onGenerateRoute: (settings) {
        // Your onGenerateRoute logic is perfect for handling routes with arguments.
        if (settings.name == '/initial-form') {
          // It's safer to check the argument type.
          final args = settings.arguments;
          if (args is int) {
            return MaterialPageRoute(
              builder: (context) {
                return CreateDoctorProfilePage(userId: args);
              },
            );
          }
          // If args are not correct, redirect to login as a fallback.
          return MaterialPageRoute(builder: (context) => const LoginPage());
        }
        // It's good practice to have a fallback for any unhandled routes.
        assert(false, 'Need to implement ${settings.name}');
        return MaterialPageRoute(builder: (context) => const LoginPage());
      },

      // The routes map stays exactly the same. The wrapper will use these named routes.
      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const HomePage(),
        '/profile': (context) => const DoctorProfilePage(),
        // We no longer need the '/' route, but it doesn't hurt to keep it.
      },
    );
  }
}