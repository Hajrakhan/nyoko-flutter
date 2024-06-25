import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/notification_controller.dart';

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
            final message = Message.fromJson(data['messages_past'][i]);
            messages.value.add(message);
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
      print('connected');

      // ignore: empty_catches
    } catch (e) {}
  }

  void addMessage(Message message) {
    // Check if the message ID is not already present in _messages list
    bool isMessagePresent = messages.any((msg) => msg.id == message.id);

    // If message ID is not present, add it to the beginning of the list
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
      print('sending message');
      Message messageSent = await chatController.sendMessage(message);
      int chatId = messageSent.chatId!;

      //if not already in chats
      if (chats.indexWhere((element) => element.chat!.id == chatId) == -1) {}
      //now add the last message to the chat
      // paginatedChats[paginatedChats.indexWhere((element) => element.chat!.id == chatId)].message =
      // messageSent;
      //add message to the list of messages
      addMessage(messageSent);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> getChats() async {
    try {
      chatIsLoading.value = true;
      await ChatController.getChats(null, null).then((value) => {
            chatIsLoading.value = false,
            if (chatControllerGetx.chats != value) chats = value,
            chatIsLoading.value = false
          });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> disconnectFromChat() async {
    try {
      await chatController.disconnectFromChat();
    } catch (e) {
      rethrow;
    }
  }
}
