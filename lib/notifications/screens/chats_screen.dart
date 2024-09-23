import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/messages/messages-web.dart';
import 'package:nyoko/notifications/tabs/chat_tab.dart';
import 'package:shimmer/shimmer.dart';

class ChatsScreen extends StatelessWidget {
  NotificationController notificationController = Get.find();
  ChatControllerGetx chatControllerGetx = Get.find();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return web(context);
      } else {
        return web(context);
      }
    });
  }

  Widget web(context) {
    return Scaffold(
        appBar: MyAppBar(),
        body: Padding(
          padding: EdgeInsets.only(
            left: AlignmentConstants.getHorizontalPaddingWeb(context),
            right: AlignmentConstants.getHorizontalPaddingWeb(context),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: MediaQuery.of(context).size.width * 0.3,
                height: MediaQuery.of(context).size.height * 0.9,
                child: ChatTab(
                  isWeb: true,
                ),
              ),
              Obx(() => chatControllerGetx.isSelected.value != -1
                  ? MessagesScreenWeb()
                  : SizedBox())
            ],
          ),
        ));
  }

  Widget app(context) {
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
