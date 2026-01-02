import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Define the primary and secondary colors consistent with your app
  final Color primaryColor = Color(0xFF0A7E8B); // Teal primary color
  final Color secondaryColor = Color(0xFFE3F2FD); // Light blue background

  bool _receiveAppointmentNotifications = true;
  bool _receiveMessageNotifications = true;
  bool _receiveCommunityNotifications = true;
  bool _enableBiometricLogin = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
        iconTheme: IconThemeData(color: Colors.white), // Set back arrow color to white
      ),
      backgroundColor: secondaryColor, // Use the light blue background
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Account Settings Section
            _buildSectionHeader('Account Settings'),
            Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.only(bottom: 16.0),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.person, color: primaryColor),
                    title: Text('Edit Profile'),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      // Navigate to Edit Profile Page
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Edit Profile tapped!')),
                      );
                    },
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: Icon(Icons.lock, color: primaryColor),
                    title: Text('Change Password'),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      // Navigate to Change Password Page
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Change Password tapped!')),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Notification Preferences Section
            _buildSectionHeader('Notification Preferences'),
            Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.only(bottom: 16.0),
              child: Column(
                children: [
                  SwitchListTile(
                    activeColor: primaryColor,
                    title: Text('New Appointment Notifications'),
                    value: _receiveAppointmentNotifications,
                    onChanged: (bool value) {
                      setState(() {
                        _receiveAppointmentNotifications = value;
                      });
                    },
                    secondary: Icon(Icons.calendar_today, color: primaryColor),
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  SwitchListTile(
                    activeColor: primaryColor,
                    title: Text('Patient Message Notifications'),
                    value: _receiveMessageNotifications,
                    onChanged: (bool value) {
                      setState(() {
                        _receiveMessageNotifications = value;
                      });
                    },
                    secondary: Icon(Icons.message, color: primaryColor),
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  SwitchListTile(
                    activeColor: primaryColor,
                    title: Text('Community Updates & Announcements'),
                    value: _receiveCommunityNotifications,
                    onChanged: (bool value) {
                      setState(() {
                        _receiveCommunityNotifications = value;
                      });
                    },
                    secondary: Icon(Icons.people, color: primaryColor),
                  ),
                ],
              ),
            ),

            // Security Settings Section
            _buildSectionHeader('Security'),
            Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.only(bottom: 16.0),
              child: Column(
                children: [
                  SwitchListTile(
                    activeColor: primaryColor,
                    title: Text('Enable Biometric Login (Fingerprint/Face ID)'),
                    value: _enableBiometricLogin,
                    onChanged: (bool value) {
                      setState(() {
                        _enableBiometricLogin = value;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Biometric login preference updated')),
                        );
                      });
                    },
                    secondary: Icon(Icons.fingerprint, color: primaryColor),
                  ),
                ],
              ),
            ),

            // General App Settings Section
            _buildSectionHeader('App Preferences'),
            Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.only(bottom: 16.0),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.language, color: primaryColor),
                    title: Text('Language'),
                    subtitle: Text('English'), // Can be dynamic
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Language selection tapped!')),
                      );
                    },
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: Icon(Icons.color_lens, color: primaryColor),
                    title: Text('Theme'),
                    subtitle: Text('Light'), // Can be dynamic
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Theme selection tapped!')),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Support & About Section
            _buildSectionHeader('Support & About'),
            Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.help_outline, color: primaryColor),
                    title: Text('Help & Support'),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Help & Support tapped!')),
                      );
                    },
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: Icon(Icons.feedback, color: primaryColor),
                    title: Text('Send Feedback'),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Send Feedback tapped!')),
                      );
                    },
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: Icon(Icons.info_outline, color: primaryColor),
                    title: Text('About Doctor Connect'),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('About tapped!')),
                      );
                    },
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: Icon(Icons.policy, color: primaryColor),
                    title: Text('Privacy Policy'),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Privacy Policy tapped!')),
                      );
                    },
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: Icon(Icons.description, color: primaryColor),
                    title: Text('Terms of Service'),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Terms of Service tapped!')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget to build consistent section headers
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24.0, bottom: 8.0, left: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: primaryColor,
        ),
      ),
    );
  }
}
