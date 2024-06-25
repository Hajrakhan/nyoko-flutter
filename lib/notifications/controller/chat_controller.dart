import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/chat_model.dart';

class ChatControllerGetx extends GetxController {
  static const _pageSize = 5;
  Rx<PagingController<int, ChatModel>> pagingController =
      Rx(PagingController(firstPageKey: 0));
  RxList<ChatModel> chats = <ChatModel>[].obs;

  @override
  void onInit() {
    pagingController.value.addPageRequestListener((pageKey) {
      getPaginatedChats(
        pageKey,
      );
    });
    super.onInit();
  }

  Future<void> getPaginatedChats(int pageKey) async {
    try {
      List<ChatModel> newItems =
          await ChatController.getChats(pageKey, _pageSize);

      final isLastPage = newItems.length < _pageSize;
      if (isLastPage) {
        pagingController.value.appendLastPage(newItems);
      } else {
        final nextPageKey = pageKey + newItems.length;
        pagingController.value.appendPage(newItems, nextPageKey);
      }
    } catch (error) {
      pagingController.value.error = error;
    }
  }

  Future<void> getChats() async {
    try {
      await ChatController.getChats(null, null).then((value) => {
            if (chats != value) chats.value = value,
          });
    } catch (e) {
      rethrow;
    }
  }
}
