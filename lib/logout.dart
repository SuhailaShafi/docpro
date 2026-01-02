import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart'; // Import your login page

/// This page has one purpose: to log the user out and redirect.
/// It shows a loading spinner while it works.
class LogoutPage extends StatefulWidget {
  @override
  _LogoutPageState createState() => _LogoutPageState();
}

class _LogoutPageState extends State<LogoutPage> {
  @override
  void initState() {
    super.initState();
    // Start the logout process as soon as the page is built
    _performLogout();
  }

  Future<void> _performLogout() async {
    // 1. Clear the saved user session from the device
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // This removes all data from SharedPreferences

    // 2. Navigate to the login screen and remove all other screens
    //    so the user cannot press "back" to get into the app.
    //    We use a short delay to ensure the UI has time to build.
    Future.delayed(Duration(milliseconds: 500), () {
      if (mounted) { // Check if the widget is still in the tree
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => LoginPage()),
              (Route<dynamic> route) => false,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Display a simple loading screen while logging out
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text(
              'Logging you out...',
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}