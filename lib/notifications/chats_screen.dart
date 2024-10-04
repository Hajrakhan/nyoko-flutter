import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/tabs/chat_tab.dart';

class ChatsScreen extends StatelessWidget {
  NotificationController notificationController = Get.find();

  ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(
            top: AlignmentConstants.topPadding,
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReusedWidgets.topBar(title: "Inbox"),
            Expanded(
              flex: 9,
              child: ChatTab(),
            )
          ],
        ),
      ),
    );
  }
}
