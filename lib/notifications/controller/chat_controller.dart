import 'package:get/get.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/models/unread_messages_model.dart';
import 'package:nyoko/splash/auth_controller.dart';

class ChatControllerGetx extends GetxController {
  Rx<UnreadNotifications> unreadNotifications = UnreadNotifications().obs;
  ChatController chatController = ChatController();
  Rx<ChatModel> chat = ChatModel().obs;
  RxInt tabNumber = 0.obs;

  RxBool isLoading = false.obs;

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
      return unreadNotifications.value.photographerUnreadChats ?? 0;
    } else {
      return unreadNotifications.value.userUnreadChats ?? 0;
    }
  }

  bool get hasUnreadMessages {
    int? m1 = unreadNotifications.value.photographerUnreadChats ?? 0;

    int? m2 = unreadNotifications.value.userUnreadChats ?? 0;
    return m1 > 0 || m2 > 0;
  }

  int get newMessagesCountPhotographer {
    return unreadNotifications.value.photographerUnreadChats ?? 0;
  }

  int get newMessagesCountUser {
    return unreadNotifications.value.userUnreadChats ?? 0;
  }

  int get newNotificationCount {
    if (AuthController().isVerifiedPhotographer) {
      return unreadNotifications.value.photographerUnreadNotifications ?? 0;
    } else {
      return unreadNotifications.value.userUnreadNotifications ?? 0;
    }
  }

  int get haveNewNotificationsOnOtherSide {
    int userUnreadChats = unreadNotifications.value.userUnreadChats ?? 0;
    int photographerUnreadChats =
        unreadNotifications.value.photographerUnreadChats ?? 0;
    int userUnreadNotifications =
        unreadNotifications.value.userUnreadNotifications ?? 0;
    int photographerUnreadNotifications =
        unreadNotifications.value.photographerUnreadNotifications ?? 0;

    if (AuthController().isVerifiedPhotographer) {
      return userUnreadChats + userUnreadNotifications;
    } else {
      return photographerUnreadNotifications + photographerUnreadChats;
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
