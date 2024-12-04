import 'package:flutter/material.dart';
import 'package:nyoko/packages/notifications/screens/notifications/notification-app.dart';
import 'package:nyoko/packages/notifications/screens/notifications/notifications-web.dart';

class NotificationsScreen extends StatelessWidget {
  NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return NotificationsScreenWeb();
      } else {
        return NotificationAppScreen();
      }
    });
  }
}
