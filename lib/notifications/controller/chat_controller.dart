import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/splash/auth_controller.dart';

class ChatControllerGetx extends GetxController {
  static const _pageSize = 5;
  Rx<PagingController<int, ChatModel>> pagingController =
      Rx(PagingController(firstPageKey: 0));

  RxList<ChatModel> chats = <ChatModel>[].obs;
  ChatController chatController = ChatController();
  Rx<ChatModel> chat = ChatModel().obs;
  RxInt isSelected = (-1).obs;

  RxBool isLoading = false.obs;
  @override
  void onInit() {
    isLoading.value = true;

    getChats();

    pagingController.value.addPageRequestListener((pageKey) {
      getPaginatedChats(
        pageKey,
      );
    });

    super.onInit();
  }

  // Function to reinitialize the PagingController
  void reinitializePagingController() {
    chats.value = [];
    getChats();
    if (kIsWeb) {
      pagingController.value.dispose();
      pagingController.value = PagingController(firstPageKey: 0);
      pagingController.value.addPageRequestListener((pageKey) {
        getPaginatedChats(
          pageKey,
        );
      });
    }
  }

  Future<void> getPaginatedChats(int pageKey) async {
    try {
      List<ChatModel> newItems =
          await ChatController.getChats(pageKey, _pageSize);

      if (pageKey == 0) {
        isSelected.value = 0;
        if (newItems.isNotEmpty) {
          chat.value = newItems[0];
        }
      }
      List<ChatModel> filteredNewItems = newItems;
      if (pagingController.value.itemList != null) {
        filteredNewItems = newItems.where((newItem) {
          return !pagingController.value.itemList!
              .any((currentItem) => currentItem.chat!.id == newItem.chat!.id);
        }).toList();
      } else {
        filteredNewItems = newItems;
      }

      final isLastPage = filteredNewItems.length < _pageSize;
      if (isLastPage) {
        pagingController.value.appendLastPage(filteredNewItems);
      } else {
        getChats();
        final nextPageKey = pageKey + filteredNewItems.length;
        pagingController.value.appendPage(filteredNewItems, nextPageKey);
      }
    } catch (error) {
      pagingController.value.error = error;
    }
  }

  Future<void> getChats() async {
    try {
      await ChatController.getChats(null, null).then((value) => {
            if (chats != value) {chats.value = value, isLoading.value = false}
          });
    } catch (e) {
      rethrow;
    }
  }

  int get newMessagesCount {
    // await getChats();
    // ignore: prefer_is_empty
    if (chats.length < 0) {
      return 0;
    }
    if (AuthController().isVerifiedPhotographer) {
      int messagesCount = chats
          .where((e) =>
              e.message?.seen == false &&
              e.message?.userId!.id != e.chat?.photographerId!.id)
          .toList()
          .length;

      return messagesCount;
    } else {
      int messagesCount = chats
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

      return messagesCount;
    }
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
