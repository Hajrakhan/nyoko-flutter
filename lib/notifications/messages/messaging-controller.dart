import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_uxcam/flutter_uxcam.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';

class MessagingController extends GetxController {
  static const _pageSize = 10;
  ChatController chatController = ChatController();
  List<ChatModel> chats = [];
  List<ChatModel> paginatedChats = [];
  ChatControllerGetx chatControllerGetx = Get.find();
  int? unreadMessageLength;
  RxList<Message> messages = <Message>[].obs;
  Rx<PagingController<int, Message>> messagesPagingController =
      Rx(PagingController(firstPageKey: 0, invisibleItemsThreshold: 5));
  RxInt currentChatId = 0.obs;
  RxBool messagesIsLoading = true.obs;
  RxString connectingToChat = 'Connecting...'.obs;

  final ScrollController scrollController = ScrollController();
  @override
  void onInit() {
    super.onInit();
  }

  Future<void> connectToChat(int id) async {
    connectingToChat.value = 'Connecting...';
    try {
      final chat = await chatController.connectToChat(id);

      chat.stream
          .where((event) => event != 'messages_past')
          .listen((event) async {
        //listen to new messages
        try {
          connectingToChat.value = 'Connected';
        } catch (e) {
          debugPrint(e.toString());
        }
        var newMessage = json.decode(event);
        if (newMessage['message'] != null) {
          final messageNew = Message.fromJson(newMessage['message']);

          addMessage(messageNew);
        }
      });
      messages.refresh();
    } catch (e) {
      FlutterUxcam.logEvent('Error connecting to chat $e');
    }
  }

  void initMessagesPagingController() {
    messagesPagingController.value =
        PagingController(firstPageKey: 0, invisibleItemsThreshold: 5);
  }

  void addMessage(Message message) {
    // Check if the message ID is not already present in _messages list
    bool isMessagePresent = messages.any((msg) => msg.id == message.id);
    if (!isMessagePresent) {
      messages.insert(0, message);
      messagesPagingController.value.itemList?.insert(0, message);
    }
    messagesPagingController.value.notifyListeners();
  }

  Future<void> seen(int id) async {
    try {
      await chatController.markChatAsRead(id);
      chatControllerGetx.chats
          .firstWhere((element) => element.chat!.id == id)
          .message!
          .seen = true;
      chatControllerGetx.chats.refresh();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendMessage(Message message) async {
    try {
      Message messageSent = await chatController.sendMessage(message.toMap());
      int chatId = messageSent.chatId!;
      if (chats.indexWhere((element) => element.chat!.id == chatId) == -1) {}
      addMessage(messageSent);
      chatControllerGetx.pagingController.value.refresh();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendLocation(Message message) async {
    try {
      Message messageSent = await chatController.sendMessage(message.toMap());
      int chatId = messageSent.chatId!;
      if (chats.indexWhere((element) => element.chat!.id == chatId) == -1) {}
      addMessage(messageSent);
      chatControllerGetx.pagingController.value.refresh();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> getPaginatedMessages(int pageKey, int chatId) async {
    try {
      final skip = pageKey * _pageSize;

      List<Message> newMessages = await chatController.getPaginatedMessages(
        chatId,
        _pageSize,
        skip,
      );

      if (newMessages.isEmpty && pageKey == 0) {
        // No messages at all
        messagesPagingController.value.appendLastPage([]);
      } else if (newMessages.isEmpty) {
        // No more messages, but we had some before
        messagesPagingController.value.appendLastPage([]);
      } else {
        final nextPageKey = pageKey + 1;
        messagesPagingController.value.appendPage(newMessages, nextPageKey);
      }
    } catch (e) {
      messagesPagingController.value.error = e;
    }
  }

  sendImage(
    List<XFile> images,
    chatId,
    context,
  ) async {
    for (int i = 0; i < images.length; i++) {
      try {
        Uint8List bytes = await images[i].readAsBytes();
        Message messageSent1;

        if (kIsWeb) {
          messageSent1 =
              await chatController.sendFileByWeb(bytes, chatId, false);
        } else {
          messageSent1 = await chatController.sendFile(images[i].path, chatId);
        }
        messageSent1.chatId = chatId;
        if (chats.indexWhere((element) => element.chat!.id == chatId) == -1) {}
        addMessage(messageSent1);

        chatControllerGetx.pagingController.value.refresh();
      } catch (e) {
        rethrow;
      }
    }
    EasyLoading.dismiss();
  }

  sendFile(
    FilePickerResult file,
    chatId,
    context,
  ) async {
    try {
      Message messageSent1;
      if (kIsWeb) {
        messageSent1 = await chatController.sendFileByWeb(
            file.files.first.bytes!, chatId, true);
      } else {
        messageSent1 =
            await chatController.sendFile(file!.paths.first!, chatId);
      }
      messageSent1.chatId = chatId;
      if (chats.indexWhere((element) => element.chat!.id == chatId) == -1) {}
      addMessage(messageSent1);

      print(messageSent1.toString());

      chatControllerGetx.pagingController.value.refresh();
    } catch (e) {
      rethrow;
    }
    EasyLoading.dismiss();
  }

  downloadOneImage(String url) async {}

  Future<void> disconnectFromChat() async {
    try {
      await chatController.disconnectFromChat();
      //clear messages
      clearMessages();
    } catch (e) {
      rethrow;
    }
  }

  void clearMessages() {
    messages.value = [];
    messagesPagingController.value.itemList?.clear();
    messagesPagingController.value.refresh();
    messagesPagingController.value.dispose();
  }

  @override
  void dispose() {
    super.dispose();
    clearMessages();
    chatController.disconnectFromChat();
  }
}
