// lib/auth_wrapper.dart

import 'package:flutter/material.dart';
import 'package:docpro/services/auth_service.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    _redirect();
  }

  Future<void> _redirect() async {
    // We need to wait for the first frame to be rendered, otherwise the
    // navigator context might not be ready.
    await Future.delayed(Duration.zero);

    final authService = AuthService.instance;
    final String route = authService.initialRoute;

    // For '/initial-form', we may need to pass arguments
    if (route == '/initial-form' && authService.currentUser != null) {
      Navigator.of(context).pushReplacementNamed(
        route,
        arguments: authService.currentUser!.id,
      );
    } else {
      Navigator.of(context).pushReplacementNamed(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show a loading indicator while we determine where to go.
    // This is shown for a fraction of a second.
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}