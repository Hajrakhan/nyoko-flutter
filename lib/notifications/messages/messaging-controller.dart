import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';

class MessagingController extends GetxController {
  ChatController chatController = ChatController();
  List<ChatModel> chats = [];
  List<ChatModel> paginatedChats = [];
  ChatControllerGetx chatControllerGetx = Get.find();
  int? unreadMessageLength;
  RxList<Message> messages = <Message>[].obs;
  RxBool chatIsLoading = false.obs;

  Future<void> connectToChat(int id) async {
    chatIsLoading.value = true;

    try {
      messages.value = [];
      messages.refresh();
      final chat = await chatController.connectToChat(id);

      chat.stream
          .where((event) => event != 'messages_past')
          .listen((event) async {
        //listen to new messages
        try {
          final data = json.decode(event);
          for (var i = 0; i < data['messages_past'].length; i++) {
            try {
              print(i);
              final message = Message.fromJson(data['messages_past'][i]);

              if (!messages.any((msg) => msg.id == message.id)) {
                messages.add(message);
              }
            } catch (e) {
              print(e);
            }
          }
          chatIsLoading.value = false;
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
      print(e);
    }
  }

  void addMessage(Message message) {
    // Check if the message ID is not already present in _messages list
    bool isMessagePresent = messages.any((msg) => msg.id == message.id);
    if (!isMessagePresent) {
      messages.insert(0, message);
    }
    messages.refresh();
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

  sendImage(
    List<XFile> images,
    chatId,
    context,
  ) async {
    for (int i = 0; i < images.length; i++) {
      try {
        Message messageSent =
            await chatController.sendFile(images[i].path, chatId);
        if (chats.indexWhere((element) => element.chat!.id == chatId) == -1) {}
        chatControllerGetx.pagingController.value.refresh();
      } catch (e) {
        rethrow;
      }
    }
    EasyLoading.dismiss();
  }

  sendFile(
    String file,
    chatId,
    context,
  ) async {
    try {
      Message messageSent = await chatController.sendFile(file, chatId);
      if (chats.indexWhere((element) => element.chat!.id == chatId) == -1) {}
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
    } catch (e) {
      rethrow;
    }
  }
}
