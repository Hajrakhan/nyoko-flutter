import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/splash/auth_controller.dart';

class ChatControllerGetx extends GetxController {
  static const _pageSize = 5;

  RxList<ChatModel> chats = <ChatModel>[].obs;
  ChatController chatController = ChatController();
  Rx<ChatModel> chat = ChatModel().obs;
  RxInt isSelected = (-1).obs;

  RxBool isLoading = false.obs;
  @override
  void onInit() {
    isLoading.value = true;
    getChats();

    super.onInit();
  }

  // Function to reinitialize the PagingController
  void reinitializePagingController() {
    chats.value = [];
    getChats();
  }

  Future<void> getChats() async {
    try {
      await ChatController.getChats(null, null).then((value) => {
            if (chats.length != value.length)
              {
                chats.value = value,
                isLoading.value = false,
                print("chat length is : ${chats.length}"),
                chats.refresh()
              }
          });
    } catch (e) {
      rethrow;
    }
  }

  int get newMessagesCount {
    // await getChats();
    // ignore: prefer_is_empty
    int messagesCount;
    if (chats.length < 0) {
      messagesCount = 0;
    }
    if (AuthController().isVerifiedPhotographer) {
      print('chat length in new message count is, ${chats.length}');
      messagesCount = chats
          .where((e) =>
              e.message?.seen == false &&
              e.message?.userId!.id != e.chat?.photographerId!.id)
          .toList()
          .length;
    } else {
      messagesCount = chats
          .where((e) {
            if (e.message != null) {
              return e.message!.seen == false &&
                  e.message?.userId!.id != e.chat?.userId!.id;
            } else {
              return false;
            }
          })
          .toList()
          .length;
    }
    return messagesCount;
  }

  Future<ChatModel> createChat(int id, int u) async {
    try {
      ChatModel chat = await chatController.createChat(id, u);
      //if not already in chats
      if (chats.indexWhere((element) => element.chat!.id == chat.chat!.id) ==
          -1) {
        // chats.add(chat);
      }
      return chat;
    } catch (e) {
      rethrow;
    }
  }

  get getName => AuthController().isVerifiedPhotographer
      ? '${chat.value.chat!.userId?.firstName} ${chat.value.chat!.userId?.lastName}'
      : '${chat.value.chat!.photographerId?.firstName} ${chat.value.chat!.photographerId?.lastName}';

  get getLocation => "Qatar";

  get getId => AuthController().isVerifiedPhotographer
      ? chat.value.chat!.userId!.id!
      : chat.value.chat!.photographerId!.id!;
  get chatId => chat.value.chat!.id;

  get avatar => AuthController().isVerifiedPhotographer
      ? chat.value.chat!.userId?.profilePhoto
      : chat.value.chat!.photographerId!.profilePhoto;
}
