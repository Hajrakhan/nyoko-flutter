import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/photovault/viewPicture.dart';
import 'package:nyoko/notifications/screens/messages/messaging-controller.dart';
import 'package:nyoko/notifications/widgets/message.dart';
import 'package:nyoko/notifications/widgets/pdf_view_screen.dart';

import 'package:nyoko/Utils/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/random.dart' as functions;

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

  @override
  Widget build(BuildContext context) {
    MessagingController chatController = Get.find();

    return Obx(() {
      final messages = chatController.messagesPagingController.value.itemList;
      if (messages == null || index == null || index! >= messages.length) {
        return SizedBox(); // Return an empty widget if the data is not available yet
      }

      final message = messages[index!];
      final userId = message.userId;
      final fileMessage = message.fileMessage;

      return Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment:
              isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isMe &&
                userId?.profilePhoto != null &&
                userId!.profilePhoto!.isNotEmpty)
              showProfileImage(userId.profilePhoto),
            const SizedBox(width: 10),
            if (type == "Photo" && fileMessage?.file != null)
              showImageShared(fileMessage!.file!, context),
            if (type == "pdf") showFileShared(context, message.file!),
            if (type == "File" && fileMessage?.file != null)
              showFileShared(context, fileMessage!.file!),
            const SizedBox(width: 10),
            if (isMe &&
                userId?.profilePhoto != null &&
                userId!.profilePhoto!.isNotEmpty)
              showProfileImage(userId.profilePhoto),
          ],
        ),
      );
    });
  }

  Widget showImageShared(String imageUrl, BuildContext context) => Stack(
        children: [
          InkWell(
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => ViewPictureScreen(
                        url: imageUrl,
                        fromFile: false,
                      )));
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
            right: 0,
            top: 0,
            child: GestureDetector(
              onTap: () async {
                if (kIsWeb) {
                  await functions.WebFunctions().downloadOneImageWeb(
                    imageUrl,
                  );
                } else {
                  await PhotovaultController().downloadOneImage(imageUrl);
                }
              },
              child: Padding(
                padding: EdgeInsets.all(12),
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
            ),
          )
        ],
      );

  Widget showFileShared(BuildContext context, String fileUrl) {
    return Stack(
      children: [
        InkWell(
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => HomePagePDFPDF(fileUrl)));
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
                  color: Color(0xff1FBAFF),
                  size: 45,
                ),
              )),
        ),
        Positioned(
          right: 7,
          top: 7,
          child: GestureDetector(
            onTap: () async {
              if (kIsWeb) {
                await functions.WebFunctions().downloadOnePDFWeb(
                  fileUrl,
                );
              }
              await PhotovaultController().downloadOnePDF(fileUrl);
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
