import 'package:flutter/material.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> with SingleTickerProviderStateMixin {
  final Color primaryColor = const Color(0xFF0A7E8B);
  final Color secondaryColor = const Color(0xFFE3F2FD);

  late TabController _tabController;

  final List<Map<String, dynamic>> _notifications = [
    {
      'id': '1',
      'type': 'appointment',
      'icon': Icons.calendar_today,
      'color': const Color(0xFF4CAF50), // Green for appointments
      'title': 'New Appointment Request',
      'body': 'Patient John Doe requested an appointment for July 10th at 10:00 AM. Tap to confirm.',
      'time': DateTime.now().subtract(const Duration(minutes: 5)),
      'read': false,
    },
    {
      'id': '2',
      'type': 'message',
      'icon': Icons.message,
      'color': const Color(0xFF2196F3), // Blue for messages
      'title': 'New Message from Patient Jane Smith',
      'body': 'Jane Smith sent you a new message regarding her recent consultation. Check your inbox.',
      'time': DateTime.now().subtract(const Duration(hours: 1)),
      'read': false,
    },
    {
      'id': '3',
      'type': 'community',
      'icon': Icons.announcement,
      'color': const Color(0xFFFF9800), // Orange for announcements
      'title': 'Community Announcement: New Telemedicine Feature',
      'body': 'Exciting updates to our telemedicine platform are now live! Explore the new features.',
      'time': DateTime.now().subtract(const Duration(days: 1)),
      'read': true,
    },
    {
      'id': '4',
      'type': 'appointment',
      'icon': Icons.calendar_today,
      'color': const Color(0xFF4CAF50),
      'title': 'Appointment Reminder: Mr. David Lee',
      'body': 'Reminder: Your appointment with Mr. David Lee is tomorrow at 2:00 PM. Please be prepared.',
      'time': DateTime.now().subtract(const Duration(days: 2)),
      'read': true,
    },
    {
      'id': '5',
      'type': 'community',
      'icon': Icons.school,
      'color': const Color(0xFF9C27B0), // Purple for CME
      'title': 'New CME Course Available: Pediatric Emergencies',
      'body': 'A new continuing medical education course has been added to your dashboard. Enroll now!',
      'time': DateTime.now().subtract(const Duration(days: 3)),
      'read': false,
    },
    {
      'id': '6',
      'type': 'message',
      'icon': Icons.medical_services,
      'color': const Color(0xFF009688), // Teal for general updates
      'title': 'System Update: Minor Bug Fixes',
      'body': 'We have deployed an update to improve app performance and stability. Thank you for your patience.',
      'time': DateTime.now().subtract(const Duration(days: 7)),
      'read': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this); // All, Unread, Appointments, Messages, Community
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Function to format time for display
  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} mins ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  void _markAsRead(String id) {
    setState(() {
      final index = _notifications.indexWhere((notif) => notif['id'] == id);
      if (index != -1) {
        _notifications[index]['read'] = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Notification marked as read!')),
    );
  }

  void _markAllAsRead(List<Map<String, dynamic>> filteredNotifications) {
    setState(() {
      for (var notification in filteredNotifications) {
        notification['read'] = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All visible notifications marked as read!')),
    );
  }

  List<Map<String, dynamic>> _getFilteredNotifications(int tabIndex) {
    switch (tabIndex) {
      case 0: // All
        return _notifications;
      case 1: // Unread
        return _notifications.where((notif) => !notif['read']).toList();
      case 2: // Appointments
        return _notifications.where((notif) => notif['type'] == 'appointment').toList();
      case 3: // Messages
        return _notifications.where((notif) => notif['type'] == 'message').toList();
      case 4: // Community
        return _notifications.where((notif) => notif['type'] == 'community').toList();
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          PopupMenuButton<String>(
            onSelected: (String value) {
              if (value == 'mark_all_read') {
                int currentTabIndex = _tabController.index;
                List<Map<String, dynamic>> visibleNotifications = _getFilteredNotifications(currentTabIndex);
                _markAllAsRead(visibleNotifications);
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'mark_all_read',
                child: Text('Mark all as read'),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Unread'),
            Tab(text: 'Appointments'),
            Tab(text: 'Messages'),
            Tab(text: 'Community'),
          ],
        ),
      ),
      backgroundColor: secondaryColor,
      body: TabBarView(
        controller: _tabController,
        children: List.generate(5, (index) {
          final filteredNotifications = _getFilteredNotifications(index);
          if (filteredNotifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No notifications in this category.',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: filteredNotifications.length,
            itemBuilder: (context, itemIndex) {
              final notification = filteredNotifications[itemIndex];
              return _NotificationItem(
                notification: notification,
                onTap: () => _markAsRead(notification['id']),
                primaryColor: primaryColor,
              );
            },
          );
        }),
      ),
    );
  }
}

// Custom widget for a single notification item for better reusability and cleaner code
class _NotificationItem extends StatelessWidget {
  const _NotificationItem({
    required this.notification,
    required this.onTap,
    required this.primaryColor,
  });

  final Map<String, dynamic> notification;
  final VoidCallback onTap;
  final Color primaryColor;

  @override
  Widget build(BuildContext context) {
    final bool isRead = notification['read'];
    return Card(
      color: isRead ? Colors.white : primaryColor.withOpacity(0.08),
      elevation: isRead ? 2 : 4,
      margin: const EdgeInsets.only(bottom: 12.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: notification['color'].withOpacity(0.15),
                radius: 24,
                child: Icon(notification['icon'], color: notification['color'], size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification['title'],
                      style: TextStyle(
                        fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification['body'],
                      style: TextStyle(
                        color: Colors.grey[800],
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatTime(notification['time']),
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isRead)
                Padding(
                  padding: const EdgeInsets.only(left: 8.0, top: 4.0),
                  child: Icon(Icons.circle, size: 10, color: primaryColor),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Define _formatTime here as it's part of the presentation logic for _NotificationItem
  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} mins ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}



// import 'package:flutter/material.dart';

// class NotificationsPage extends StatefulWidget {
//   const NotificationsPage({super.key});

//   @override
//   State<NotificationsPage> createState() => _NotificationsPageState();
// }

// class _NotificationsPageState extends State<NotificationsPage> {
//   // Define the primary and secondary colors consistent with your app
//   final Color primaryColor = Color(0xFF0A7E8B); // Teal primary color
//   final Color secondaryColor = Color(0xFFE3F2FD); // Light blue background

//   // Mock data for notifications
//   final List<Map<String, dynamic>> _notifications = [
//     {
//       'id': '1',
//       'icon': Icons.calendar_today,
//       'color': const Color(0xFF4CAF50), // Green for appointments
//       'title': 'New Appointment Request',
//       'body': 'Patient John Doe requested an appointment for July 10th at 10:00 AM.',
//       'time': '5 minutes ago',
//       'read': false,
//     },
//     {
//       'id': '2',
//       'icon': Icons.message,
//       'color': const Color(0xFF2196F3), // Blue for messages
//       'title': 'New Message from Patient Jane Smith',
//       'body': 'Jane Smith sent you a new message regarding her recent consultation.',
//       'time': '1 hour ago',
//       'read': false,
//     },
//     {
//       'id': '3',
//       'icon': Icons.announcement,
//       'color': const Color(0xFFFF9800), // Orange for announcements
//       'title': 'Community Announcement: New Telemedicine Feature',
//       'body': 'Exciting updates to our telemedicine platform are now live!',
//       'time': 'Yesterday',
//       'read': true,
//     },
//     {
//       'id': '4',
//       'icon': Icons.calendar_today,
//       'color': const Color(0xFF4CAF50),
//       'title': 'Appointment Reminder: Mr. David Lee',
//       'body': 'Reminder: Your appointment with Mr. David Lee is tomorrow at 2:00 PM.',
//       'time': '2 days ago',
//       'read': true,
//     },
//     {
//       'id': '5',
//       'icon': Icons.school,
//       'color': const Color(0xFF9C27B0), // Purple for CME
//       'title': 'New CME Course Available: Pediatric Emergencies',
//       'body': 'A new continuing medical education course has been added to your dashboard.',
//       'time': '3 days ago',
//       'read': true,
//     },
//   ];

//   // Function to mark a notification as read (for demonstration)
//   void _markAsRead(String id) {
//     setState(() {
//       final index = _notifications.indexWhere((notif) => notif['id'] == id);
//       if (index != -1) {
//         _notifications[index]['read'] = true;
//       }
//     });
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Notification marked as read!')),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Notifications',
//           style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//         ),
//         backgroundColor: primaryColor,
//         iconTheme: IconThemeData(color: Colors.white), // Set back arrow color to white
//       ),
//       backgroundColor: secondaryColor, // Use the light blue background
//       body: _notifications.isEmpty
//           ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.notifications_off, size: 80, color: Colors.grey[400]),
//                   SizedBox(height: 16),
//                   Text(
//                     'No new notifications',
//                     style: TextStyle(fontSize: 18, color: Colors.grey[600]),
//                   ),
//                 ],
//               ),
//             )
//           : ListView.builder(
//               padding: const EdgeInsets.all(16.0),
//               itemCount: _notifications.length,
//               itemBuilder: (context, index) {
//                 final notification = _notifications[index];
//                 return Card(
//                   color: notification['read'] ? Colors.white : primaryColor.withOpacity(0.05), // Slightly tinted for unread
//                   elevation: 2,
//                   margin: const EdgeInsets.only(bottom: 12.0),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                   child: ListTile(
//                     leading: CircleAvatar(
//                       backgroundColor: notification['color'].withOpacity(0.2),
//                       child: Icon(notification['icon'], color: notification['color']),
//                     ),
//                     title: Text(
//                       notification['title'],
//                       style: TextStyle(
//                         fontWeight: notification['read'] ? FontWeight.normal : FontWeight.bold,
//                         color: Colors.black87,
//                       ),
//                     ),
//                     subtitle: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         SizedBox(height: 4),
//                         Text(
//                           notification['body'],
//                           style: TextStyle(
//                             color: Colors.grey[700],
//                             fontSize: 13,
//                           ),
//                           maxLines: 2,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                         SizedBox(height: 4),
//                         Text(
//                           notification['time'],
//                           style: TextStyle(
//                             color: Colors.grey[500],
//                             fontSize: 11,
//                           ),
//                         ),
//                       ],
//                     ),
//                     trailing: notification['read']
//                         ? null
//                         : Icon(Icons.circle, size: 10, color: primaryColor), // Unread indicator
//                     onTap: () {
//                       _markAsRead(notification['id']);
//                       // Optionally navigate to a detail page for the notification
//                     },
//                   ),
//                 );
//               },
//             ),
//     );
//   }
// }
