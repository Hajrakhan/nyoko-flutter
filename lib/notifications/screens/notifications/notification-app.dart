import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/screens/notifications/notification_tabs.dart';

class NotificationAppScreen extends StatelessWidget {
  NotificationAppScreen({super.key});
  final NotificationController notificationController =
      Get.put(NotificationController());

  @override
  Widget build(BuildContext context) {
    notificationController.fetchAllNotifications();
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(
          top: AlignmentConstants.topPadding,
          left: AlignmentConstants.horizontalPadding,
          right: AlignmentConstants.horizontalPadding,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReusedWidgets.topBar(title: "Notifications"),
            Expanded(
              flex: 9,
              child: NotificationTabs(
                isWeb: false,
                notificationController: notificationController,
              ),
            ),
            AlignmentConstants().bottomPaddingConst(context),
          ],
        ),
      ),
    );
  }
}
