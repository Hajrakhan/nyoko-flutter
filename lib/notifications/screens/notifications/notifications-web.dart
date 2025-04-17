import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/screens/notifications/notification_tabs.dart';

class NotificationsScreenWeb extends StatelessWidget {
  NotificationsScreenWeb({super.key});
  final NotificationController notificationController =
      Get.put(NotificationController());

  @override
  Widget build(BuildContext context) {
    notificationController.fetchAllNotifications();

    return Scaffold(
      appBar: MyAppBar(),
      body: Padding(
        padding: EdgeInsets.only(
          left: AlignmentConstants.getHorizontalPaddingWeb(context),
          right: AlignmentConstants.getHorizontalPaddingWeb(context),
          top: 60,
        ),
        child: NotificationTabs(
          isWeb: true,
          notificationController: notificationController,
        ),
      ),
    );
  }
}
