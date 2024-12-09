import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/models/unread_messages_model.dart';
import 'package:nyoko/splash/auth_controller.dart';

class ChatControllerGetx extends GetxController {
  static const _pageSize = 5;

  Rx<UnreadNotifications> unreadNotifications = UnreadNotifications().obs;
  ChatController chatController = ChatController();
  Rx<ChatModel> chat = ChatModel().obs;
  RxInt isSelected = (-1).obs;

  RxBool isLoading = false.obs;
  @override
  void onInit() {
    isLoading.value = true;
    getUnreadMessagesCount();

    super.onInit();
  }

  Future<void> getUnreadMessagesCount() async {
    try {
      await ChatController.getUnreadMessagesCount().then((value) => {
            unreadNotifications.value = value!,
            isLoading.value = false,
          });
    } catch (e) {
      rethrow;
    }
  }

  int get newMessagesCount {
    if (AuthController().isVerifiedPhotographer) {
      return unreadNotifications.value.photographerUnreadChats!;
      //   messagesCount = 0;
    } else {
      return unreadNotifications.value.userUnreadChats!;
    }
  }

  Future<ChatModel> createChat(int id, int u) async {
    try {
      ChatModel chat = await chatController.createChat(id, u);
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
