// lib/splash_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  // This widget accepts the destination route name from main.dart
  final String initialRoute;
  const SplashScreen({super.key, required this.initialRoute});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    // This timer will wait for 3 seconds before navigating.
    Timer(const Duration(seconds: 3), () {
      // Use pushReplacementNamed to go to the correct route and prevent
      // the user from being able to press "back" to return to the splash screen.
      Navigator.of(context).pushReplacementNamed(widget.initialRoute);
    });
  }

  @override
  Widget build(BuildContext context) {
    // This widget should look IDENTICAL to your native splash screen
    // to ensure a seamless transition.
    return Scaffold(
      // Use the same background color you set in pubspec.yaml
      backgroundColor: Colors.white,
      body: Center(
        child: SizedBox(
          width: 150, // Adjust the size of your logo as needed
          // IMPORTANT: Make sure this asset path is correct and configured in your pubspec.yaml
          child: Image.asset('assets/images/proper_splash_screen_1080x1920.jpeg'),
        ),
      ),
    );
  }
}