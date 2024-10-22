import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/messages/Widgets/show_messages.dart';
import 'package:nyoko/notifications/messages/messages-web.dart';
import 'package:nyoko/notifications/messages/messaging-controller.dart';
import 'package:nyoko/notifications/messages/messaging.dart';
import 'package:nyoko/notifications/tabs/chat_tab.dart';
import 'package:nyoko/persistent-tab-view/persistent_bottom_nav_bar.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';

class ChatScreenWeb extends StatelessWidget {
  final NotificationController notificationController = Get.find();
  final ChatControllerGetx chatControllerGetx = Get.find();
  final ProfileController profileController = Get.put(ProfileController());

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final paddingHorizontal =
        AlignmentConstants.getHorizontalPaddingWeb(context);
    double width1 = screenWidth * 0.3;
    double width2 = screenWidth * 0.53;

    return Scaffold(
      appBar: MyAppBar(),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: paddingHorizontal),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: width1,
              height: screenHeight * 0.9,
              child: ChatTab(isWeb: true),
            ),
            Container(
              width: 0.7,
              height: MediaQuery.of(context).size.height * 0.9,
              color: ColorConsts.kCardsColor,
            ),
            Container(
              width: width2,
              height: screenHeight * 0.9,
              child: Obx(() {
                if (chatControllerGetx.isSelected.value == -1) {
                  return const SizedBox();
                } else {
                  MessagingController messagingController =
                      Get.put(MessagingController());

                  final selectedItem = chatControllerGetx.pagingController.value
                      .itemList![chatControllerGetx.isSelected.value].chat!;
                  final isVerifiedPhotographer =
                      profileController.isVerifiedPhotographer;
                  final id = isVerifiedPhotographer
                      ? selectedItem.userId!.id
                      : selectedItem.photographerId!.id;
                  final name1 = isVerifiedPhotographer
                      ? '${selectedItem.userId!.firstName} ${selectedItem.userId!.lastName}'
                      : '${selectedItem.photographerId?.firstName} ${selectedItem.photographerId?.lastName}';
                  final name = isVerifiedPhotographer
                      ? '${selectedItem.userId!.firstName} ${selectedItem.id}'
                      : '${selectedItem.photographerId?.firstName} ${selectedItem.photographerId?.lastName}';
                  final avatar = isVerifiedPhotographer
                      ? selectedItem.userId!.profilePhoto
                      : selectedItem.photographerId?.profilePhoto;
                  print("chat id is: ${selectedItem.id}");

                  return MessagingScreenWeb(
                      inInbox: true,
                      id: id,
                      chatId: selectedItem.id,
                      name: name,
                      avatar: avatar);
                }
              }),
            ),
          ],
        ),
      ),
    );
  }
}
