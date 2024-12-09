import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/screens/inbox/inbox-user/chat-widget.dart';

class InboxScreenApp extends StatefulWidget {
  InboxScreenApp({super.key});

  @override
  State<InboxScreenApp> createState() => _InboxScreenAppState();
}

class _InboxScreenAppState extends State<InboxScreenApp> {
  NotificationController notificationController = Get.find();

  @override
  Widget build(BuildContext context) {
    ChatControllerGetx chatControllerGetx = Get.find();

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
            Expanded(flex: 9, child: ChatAppWidget())
          ],
        ),
      ),
    );
  }
}
