import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/bookings/view-bookings/widgets/request_card.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/messages/messaging-controller.dart';
import 'package:nyoko/notifications/messages/messaging.dart';
import 'package:nyoko/notifications/widgets/booking_tile.dart';
import 'package:nyoko/notifications/widgets/image_tile.dart';
import 'package:nyoko/notifications/widgets/map_tile.dart';
import 'package:nyoko/notifications/widgets/message.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

import 'package:photo_view/photo_view.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class MessagesScreenWeb extends StatefulWidget {
  const MessagesScreenWeb({super.key});

  @override
  State<MessagesScreenWeb> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreenWeb> {
  ChatControllerGetx chatControllerGetx = Get.find();
  bool? bottomsheets = false;
  final ScrollController _scrollController = ScrollController();
  MessagingController messagingController = Get.put(MessagingController());

  @override
  void initState() {
    //   //if name and avatar missing, call user API
    //   if (chatControllerGetx.getName == null) {
    //   }
    // messagingController.connectToChat(chatControllerGetx.chatId);
    messagingController
        .connectToChat(chatControllerGetx.chatId)
        .then((value) => messagingController.seen(chatControllerGetx.chatId));
    super.initState();

    //   // FirebaseAnalytics.instance.logEvent(name: 'MessagingScreen', parameters: {
    //   //   'chatId': chatControllerGetx.chatId,
    // });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        width: MediaQuery.of(context).size.width * 0.53,
        padding: const EdgeInsets.only(left: 20, right: 20, top: 20),
        child: Obx(() => Column(children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      RequestCard().image(chatControllerGetx.avatar, 30),
                      const SizedBox(
                        width: 15,
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          chatControllerGetx.chat.value.chat != null
                              ? RequestCard()
                                  .nameWidget(chatControllerGetx.getName)
                              : const SizedBox(),
                          const SizedBox(
                            height: 5,
                          ),
                          RequestCard().locationWidget(
                              chatControllerGetx.getLocation,
                              context,
                              MediaQuery.of(context).size.width * 0.1)
                        ],
                      ),
                    ],
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.1,
                    child: WebbuttonCustom(
                        title: "View Profile",
                        onPressed: () {},
                        context: context),
                  )
                ],
              ),
              Expanded(
                  child: messagingController.chatIsLoading.value == true
                      ? chatLoading()
                      : ListView.builder(
                          controller: _scrollController,
                          itemCount: messagingController.messages.length,
                          reverse: true,
                          itemBuilder: (context, index) {
                            if (messagingController.messages[index].type ==
                                "text") {
                              return MessageTile(
                                  isRead: messagingController
                                          .messages[index].seen ??
                                      false,
                                  time: timeAgo(messagingController
                                      .messages[index].created),
                                  profileImageUrl:
                                      '${messagingController.messages[index].userId!.profilePhoto}',
                                  message: messagingController
                                          .messages[index].message ??
                                      '',
                                  isMe: ProfileController().isMe(null,
                                      username: messagingController
                                          .messages[index].userId?.username));
                            } else if (messageTypeBookings.contains(
                                messagingController.messages[index].type)) {
                              return BookingTile(
                                  price:
                                      ProfileController().isVerifiedPhotographer
                                          ? messagingController
                                              .messages[index]
                                              .bookingModel!
                                              .photographerCurrencyPrice!
                                              .toString()
                                          : messagingController.messages[index]
                                              .bookingModel!.userCurrencyPrice!
                                              .toString(),
                                  index: index,
                                  messageId:
                                      messagingController.messages[index].id,
                                  type:
                                      messagingController.messages[index].type!,
                                  name: chatControllerGetx.getName,
                                  chatId: messagingController
                                      .messages[index].chatId!,
                                  isMe: ProfileController().isMe(null,
                                      username: messagingController
                                          .messages[index].userId?.username),
                                  booking: messagingController
                                      .messages[index].bookingModel,
                                  bookingId: int.parse(messagingController
                                      .messages[index].message!));
                            } else if (messageImageTypes.contains(
                                messagingController.messages[index].type)) {
                              return ImageTile(
                                  index: index,
                                  messageId:
                                      messagingController.messages[index].id,
                                  type: "Photo",
                                  name: chatControllerGetx.getName,
                                  chatId: messagingController
                                      .messages[index].chatId!,
                                  isMe: ProfileController().isMe(null,
                                      username: messagingController
                                          .messages[index].userId?.username));
                            } else if (messageDocTypes.contains(
                                messagingController.messages[index].type)) {
                              print(messagingController
                                  .messages[index].fileMessage!.file);
                              return ImageTile(
                                  index: index,
                                  messageId:
                                      messagingController.messages[index].id,
                                  type: "File",
                                  name: chatControllerGetx.getName,
                                  chatId: messagingController
                                      .messages[index].chatId!,
                                  isMe: ProfileController().isMe(null,
                                      username: messagingController
                                          .messages[index].userId?.username));
                            } else {
                              // return
                              return MapTile(
                                  cameraPosition: CameraPosition(
                                    target: messagingController
                                        .messages[index].latlng!,
                                    zoom: 16,
                                  ),
                                  latLng: messagingController
                                      .messages[index!].latlng!,
                                  index: index,
                                  isMe: ProfileController().isMe(null,
                                      username: messagingController
                                          .messages[index].userId?.username));
                            }
                          })),
              Container(
                padding: MediaQuery.of(context).viewInsets,
                decoration: const BoxDecoration(
                  color: ColorConsts.kCardsColor,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.1,
                      child: InkWell(
                          child: const Icon(Icons.add, color: Colors.white),
                          onTap: () => {
                                FocusScope.of(context).unfocus(),
                                setState(() {
                                  bottomsheets = true;
                                })
                                // showBottombar()
                              }),
                    ),
                    // textField(),
                    // sendButton("text")
                  ],
                ),
              ),

              // if (bottomsheets == true) showBottombar()
            ])));
  }

  Widget chatLoading() {
    return ListView.builder(
      itemCount: 10,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: const Color.fromRGBO(245, 245, 245, 1)!,
          child: Container(
            padding: const EdgeInsets.only(top: 8, left: 8, right: 8),
            margin: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(40),
                  ),
                ),
                const SizedBox(
                  width: 8,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 8,
                        color: Colors.white,
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Container(
                        width: double.infinity,
                        height: 8,
                        color: Colors.white,
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Container(
                        width: 40,
                        height: 8,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class MessagesScreenWeb1 extends StatefulWidget {
  MessagesScreenWeb1({super.key});

  @override
  State<MessagesScreenWeb1> createState() => _MessagesScreenWebState();
}

class _MessagesScreenWebState extends State<MessagesScreenWeb1> {
  bool? bottomsheets = false;

  final ScrollController _scrollController = ScrollController();

  final TextEditingController _messageController = TextEditingController();

  bool isLoading = false;

  final FocusNode _focusNode = FocusNode(
    canRequestFocus: true,
  );

  LatLng? myLocation = const LatLng(25.270192, 51.528550);

  double _sizeKbs = 0;

  final int maxSizeKbs = 19 * 1024;

  final TextEditingController _searchController = TextEditingController();

  bool isMapDragged = false;

  List<XFile> image = [];

  FilePickerResult? filePicked;

  Completer<GoogleMapController> _controller = Completer<GoogleMapController>();

  GoogleMapController? mapController;

  int currentIndex = 0;

  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();

  ChatControllerGetx chatControllerGetx = ChatControllerGetx();
  MessagingController messagingController = Get.put(MessagingController());

  @override
  void initState() {
    //if name and avatar missing, call user API
    if (chatControllerGetx.getName == null) {
      EasyLoading.show(status: 'Loading...');
    }

    super.initState();
    messagingController
        .connectToChat(chatControllerGetx.chatId)
        .then((value) => messagingController.seen(chatControllerGetx.chatId));
    // FirebaseAnalytics.instance.logEvent(name: 'MessagingScreen', parameters: {
    //   'chatId': chatControllerGetx.chatId,
    // });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.53,
      padding: const EdgeInsets.only(left: 20, right: 20, top: 20),
      child: Obx(() => Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      RequestCard().image("", 30),
                      const SizedBox(
                        width: 15,
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          chatControllerGetx.chat.value.chat != null
                              ? RequestCard().nameWidget(chatControllerGetx
                                  .chat.value.chat!.photographerId!.firstName!)
                              : const SizedBox(),
                          const SizedBox(
                            height: 5,
                          ),
                          RequestCard().locationWidget("location", context,
                              MediaQuery.of(context).size.width * 0.1)
                        ],
                      ),
                    ],
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.1,
                    child: WebbuttonCustom(
                        title: "View Profile",
                        onPressed: () {},
                        context: context),
                  )
                ],
              ),
            ],
          )),
    );
  }
}
