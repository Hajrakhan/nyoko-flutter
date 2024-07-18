import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/messages/messaging-controller.dart';
import 'package:nyoko/notifications/widgets/booking_tile.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/notifications/widgets/message.dart';
import 'package:nyoko/search/photogrpaher_profile.dart/photographer.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class MessagingScreen extends StatefulWidget {
  final int chatId;
  String? name;
  final int? id;
  String? avatar;
  Function()? onPressed;
  MessagingScreen(
      {super.key,
      required this.chatId,
      this.name,
      this.avatar,
      this.id,
      this.onPressed});

  @override
  State<MessagingScreen> createState() => _MessagingScreenState();
}

class _MessagingScreenState extends State<MessagingScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _messageController = TextEditingController();
  bool isLoading = false;
  final FocusNode _focusNode = FocusNode(
    canRequestFocus: true,
  );
  MessagingController chatController = Get.put(MessagingController());
  @override
  void initState() {
    //if name and avatar missing, call user API
    if (widget.name == null) {
      _fetchUserData();
      EasyLoading.show(status: 'Loading...');
    }

    super.initState();
    chatController
        .connectToChat(widget.chatId)
        .then((value) => chatController.seen(widget.chatId));
    FirebaseAnalytics.instance.logEvent(name: 'MessagingScreen', parameters: {
      'chatId': widget.chatId,
    });
  }

  Future<void> _fetchUserData() async {
    await UserData().getUserData(widget.id!).then((value) {
      setState(() {
        final data = value;
        widget.name = '${data.firstName} ${data.lastName}';
        widget.avatar = data.profilePhoto;
        EasyLoading.dismiss();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          chatController.disconnectFromChat();
          return true;
        },
        child: Obx(
          () => Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.black,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios),
                onPressed: widget.onPressed ??
                    () {
                      chatController.disconnectFromChat();
                      Navigator.of(context).pop();
                    },
              ),
              excludeHeaderSemantics: true,
              title: GestureDetector(
                onTap: () {
                  PersistentNavBarNavigator.pushNewScreen(context,
                      withNavBar: true,
                      screen: PhotographerProfile(
                        id: widget.id!,
                        fromChat: true,
                      ));
                },
                child: Row(
                  children: [
                    widget.avatar != null && widget.avatar != ''
                        ? CircleAvatar(
                            radius: 20,
                            backgroundImage: NetworkImage(widget.avatar!),
                          )
                        : const Icon(
                            Icons.person,
                            size: 40,
                          ),
                    const SizedBox(
                      width: 10,
                    ),
                    Text(
                      '${widget.name}'.capitalize!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              elevation: 10,
            ),
            body: GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
              },
              onHorizontalDragDown: (e) {
                FocusScope.of(context).unfocus();
              },
              child: Container(
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width,
                padding: const EdgeInsets.all(8),
                color: ColorConsts.kBackgroundColor,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                        child: chatController.chatIsLoading.value == true
                            ? ListView.builder(
                                itemCount: 10,
                                itemBuilder: (context, index) {
                                  return Shimmer.fromColors(
                                    baseColor: Colors.grey[300]!,
                                    highlightColor: Colors.grey[100]!,
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(40),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 8,
                                          ),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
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
                              )
                            : ListView.builder(
                                controller: _scrollController,
                                itemCount: chatController.messages.length,
                                reverse: true,
                                itemBuilder: (context, index) {
                                  // return Text(
                                  //     chatController.messages[index].type!);
                                  return chatController.messages[index].type ==
                                          "text"
                                      ? MessageTile(
                                          isRead: chatController.messages[index].seen ??
                                              false,
                                          time: timeAgo(chatController
                                              .messages[index].created),
                                          profileImageUrl:
                                              '${chatController.messages[index].userId!.profilePhoto}',
                                          message:
                                              chatController.messages[index].message ??
                                                  '',
                                          isMe: ProfileController().isMe(null,
                                              username: chatController
                                                  .messages[index]
                                                  .userId
                                                  ?.username))
                                      : chatController.messages[index].bookingModel ==
                                              null
                                          ? const SizedBox()
                                          : BookingTile(
                                              index: index,
                                              messageId: chatController
                                                  .messages[index].id,
                                              type: chatController
                                                  .messages[index].type!,
                                              name: widget.name,
                                              chatId: chatController
                                                  .messages[index].chatId!,
                                              isMe: ProfileController().isMe(null,
                                                  username: chatController
                                                      .messages[index]
                                                      .userId
                                                      ?.username),
                                              booking: chatController
                                                  .messages[index].bookingModel,
                                              bookingId: int.parse(chatController.messages[index].message!));
                                },
                              )),
                    Container(
                      decoration: const BoxDecoration(
                        color: ColorConsts.kInputFieldColor,
                        borderRadius: BorderRadius.all(
                          Radius.circular(10),
                        ),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 20,
                          ),
                          Expanded(
                            flex: 1,
                            child: TextFormField(
                                textCapitalization:
                                    TextCapitalization.sentences,
                                controller: _messageController,
                                readOnly: isLoading,
                                autofocus: true,
                                maxLines: 3,
                                minLines: 1,
                                maxLength: 1000,
                                focusNode: _focusNode,
                                //send on enter
                                // onFieldSubmitted: (value) {
                                //   //dont close keyboard
                                //   Message message = Message(
                                //     message: _messageController.text,
                                //     seen: false,
                                //     chatId: widget.chatId,
                                //     seenByUser: false,
                                //   );
                                //   _messageController.clear();
                                //   _focusNode.requestFocus();
                                //   Provider.of<ChatProvider>(context, listen: false)
                                //       .sendMessage(message);
                                // },
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  hintText: 'Type a message',
                                  hintStyle: AppStyles.smallBodySemiBold(
                                      ColorConsts.kBodyTextColor),
                                  //border radius
                                  border: InputBorder.none,
                                  //counter text
                                  counterText: '',
                                ),
                                validator: Validators.messageValidation),
                          ),
                          IconButton(
                            icon: const Icon(Icons.send, color: Colors.white),
                            onPressed: () async {
                              if (_messageController.text != "") {
                                Message message = Message(
                                  message: _messageController.text,
                                  seen: false,
                                  chatId: widget.chatId,
                                  seenByUser: false,
                                );

                                _messageController.clear();
                                _focusNode.requestFocus();
                                await chatController.sendMessage(message);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ));
  }
}
