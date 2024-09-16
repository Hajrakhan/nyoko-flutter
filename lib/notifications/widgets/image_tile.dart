import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/photovault/viewPicture.dart';
import 'package:nyoko/notifications/messages/messaging-controller.dart';
import 'package:nyoko/notifications/widgets/message.dart';
import 'package:nyoko/notifications/widgets/pdf_view_screen.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

class ImageTile extends StatelessWidget {
  final bool isMe;
  int? index;
  String? type;
  int chatId;
  String? name;
  int? messageId;

  ImageTile({
    super.key,
    this.messageId,
    this.index,
    this.type,
    this.name,
    required this.isMe,
    required this.chatId,
  });
  MessagingController chatController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment:
                isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              if (!isMe &&
                  '${chatController.messages[index!].userId!.profilePhoto}' !=
                      '')
                showProfileImage(
                    '${chatController.messages[index!].userId!.profilePhoto}'),
              const SizedBox(width: 10),
              if (type == "Photo")
                showImageShared(
                    chatController.messages[index!].fileMessage!.file, context),
              if (type == "File") showFileShared(context),
              const SizedBox(width: 10),
              if (isMe &&
                  '${chatController.messages[index!].userId!.profilePhoto}' !=
                      '')
                showProfileImage(
                    '${chatController.messages[index!].userId!.profilePhoto}'),
            ],
          ),
        ));
  }

  Widget showImageShared(imageUrl, context) => Stack(
        children: [
          InkWell(
            onTap: () {
              PersistentNavBarNavigator.pushNewScreen(context,
                  screen: ViewPictureScreen(
                    url: imageUrl,
                    fromFile: false,
                  ));
            },
            child: Container(
              width: 140,
              margin: const EdgeInsets.only(right: 5),
              height: 165,
              decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
              ),
              child: ClipRRect(
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
                child: imageLoader(
                  imageUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned(
            right: 7,
            top: 7,
            child: GestureDetector(
              onTap: () async {
                await PhotovaultController().downloadOneImage(imageUrl);
              },
              child: CircleAvatar(
                radius: 15,
                backgroundColor: Colors.white.withOpacity(0.5),
                child: const Center(
                  child: Icon(
                    Icons.download,
                    size: 18,
                    color: Color.fromARGB(255, 64, 82, 64),
                  ),
                ),
              ),
            ),
          )
        ],
      );

  Widget showFileShared(context) {
    return Stack(
      children: [
        InkWell(
          onTap: () {
            PersistentNavBarNavigator.pushNewScreen(context,
                screen: HomePagePDFPDF(
                    chatController.messages[index!].fileMessage!.file!));
          },
          child: Container(
              width: 100,
              height: 120,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ColorConsts.kCardsColor,
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
              ),
              child: const Center(
                child: Icon(
                  Icons.insert_drive_file,
                  color: const Color(0xff1FBAFF),
                  size: 45,
                ),
              )),
        ),
        Positioned(
          right: 7,
          top: 7,
          child: GestureDetector(
            onTap: () async {
              await PhotovaultController().downloadOnePDF(
                  chatController.messages[index!].fileMessage!.file!);
            },
            child: CircleAvatar(
              radius: 15,
              backgroundColor: Colors.white.withOpacity(0.5),
              child: const Center(
                child: Icon(
                  Icons.download,
                  size: 18,
                  color: Color.fromARGB(255, 64, 82, 64),
                ),
              ),
            ),
          ),
        )
      ],
    );
  }
}
