import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qap/Utils/consts/alignment_consts.dart';
import 'package:qap/Utils/navigation/web-app-bar.dart';
import 'package:qap/screens/notifications/controller/notification_controller.dart';

import '../../tabs/notification_tab.dart';

class NotificationsScreenWeb extends StatelessWidget {
  NotificationsScreenWeb({super.key});
  final NotificationController notificationController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(),
      body: Padding(
        padding: EdgeInsets.only(
          left: AlignmentConstants.getHorizontalPaddingWeb(context),
          right: AlignmentConstants.getHorizontalPaddingWeb(context),
          top: 60,
        ),
        child: NotificationTab(isWeb: true),
      ),
    );
  }
}
