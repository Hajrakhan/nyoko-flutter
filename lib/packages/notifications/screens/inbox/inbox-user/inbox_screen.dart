import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/packages/notifications/controller/notification_controller.dart';
import 'package:nyoko/packages/notifications/screens/inbox/inbox-user/inbox-screen-app.dart';
import 'package:nyoko/packages/notifications/screens/inbox/inbox-user/inbox-screen-web.dart';

class InboxScreen extends StatelessWidget {
  NotificationController notificationController = Get.find();

  InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return InboxScreenWeb();
      } else {
        return InboxScreenApp();
      }
    });
  }
}
