import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qap/Utils/consts/alignment_consts.dart';
import 'package:qap/auth/widgets/reused_widgets.dart';
import 'package:qap/screens/notifications/controller/notification_controller.dart';
import 'package:qap/screens/notifications/tabs/notification_tab.dart';

class NotificationAppScreen extends StatelessWidget {
  NotificationAppScreen({super.key});
  final NotificationController notificationController = Get.find();

  @override
  Widget build(BuildContext context) {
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
              child: NotificationTab(isWeb: false),
            ),
            AlignmentConstants().bottomPaddingConst(context),
          ],
        ),
      ),
    );
  }
}
