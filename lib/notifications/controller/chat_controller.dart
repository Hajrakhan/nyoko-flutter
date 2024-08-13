import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';

class ChatControllerGetx extends GetxController {
  static const _pageSize = 5;
  Rx<PagingController<int, ChatModel>> pagingController =
      Rx(PagingController(firstPageKey: 0));

  RxList<ChatModel> chats = <ChatModel>[].obs;
  ChatController chatController = ChatController();

  @override
  void onInit() {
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

    pagingController.value.dispose();
    pagingController.value = PagingController(firstPageKey: 0);
    pagingController.value.addPageRequestListener((pageKey) {
      getPaginatedChats(
        pageKey,
      );
    });
  }

  Future<void> getPaginatedChats(int pageKey) async {
    try {
      List<ChatModel> newItems =
          await ChatController.getChats(pageKey, _pageSize);
      List<ChatModel> filteredNewItems = newItems;
      if (pagingController.value.itemList != null) {
        filteredNewItems = newItems.where((newItem) {
          return !pagingController.value.itemList!
              .any((currentItem) => currentItem.chat!.id == newItem.chat!.id);
        }).toList();
        print("filteredNewItems.length ${filteredNewItems.length}");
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
            if (chats != value) {chats.value = value}
          });
    } catch (e) {
      rethrow;
    }
  }

  int get newMessagesCount {
    // ignore: prefer_is_empty
    if (chats.length < 0) {
      return 0;
    }
    if (ProfileController().isVerifiedPhotographer) {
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
}
