import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/screens/notifications/controller/notification_controller.dart';
import 'package:nyoko/screens/notifications/screens/notifications/notification-app.dart';
import 'package:nyoko/screens/notifications/screens/notifications/notifications-web.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationController notificationController =
      Get.put(NotificationController());
  @override
  void initState() {
    // TODO: implement initState
    notificationController.fetchAllNotifications();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 900) {
        return kIsWeb ? NotificationsScreenWeb() : NotificationAppScreen();
      } else {
        return NotificationAppScreen();
      }
    });
  }
}
