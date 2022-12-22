import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/chat.dart';

class ChatProvider with ChangeNotifier {
  ChatController chatController = ChatController();
  List<ChatModel> _chats = [];
  List<Message> _messages = [];

  List<ChatModel> get chats {
    return [..._chats];
  }

  List<Message> get messages {
    return [..._messages];
  }

  void addChat(ChatModel chat) {
    _chats.add(chat);
    notifyListeners();
  }

  void removeChat(ChatModel chat) {
    _chats.remove(chat);
    notifyListeners();
  }

  //clear messages
  void clearMessages() {
    _messages = [];
    notifyListeners();
  }

  //call this to get chats when consumer is built
  //this is called in the consumer
  ChatProvider() {
    getChats();
  }
  //get chat backend
  Future<void> getChats() async {
    try {
      final chats = await ChatController.getChats();
      _chats = [];
      for (var i = 0; i < chats.length; i++) {
        _chats.add(chats[i]);
      }
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> connectToChat(int id) async {
    try {
      _messages = [];
      final chat = await chatController.connectToChat(id);
      chat.stream
          .where((event) => event != 'messages_past')
          .listen((event) async {
        //listen to new messages
        var decoded = json.decode(event);
        try {
          final data = json.decode(event);
          for (var i = 0; i < data['messages_past'].length; i++) {
            final user = await UserData()
                .getUserData(data['messages_past'][i]['user_id']);
            data['messages_past'][i]['user_id'] = json.decode(user);
            final message = Message.fromMap(data['messages_past'][i]);
            _messages.add(message);
            notifyListeners();
          }
        } catch (e) {}

        try {
          final user =
              await UserData().getUserData(decoded['message']['user_id']);
          decoded['message']['user_id'] = json.decode(user);
          final message = Message.fromMap(decoded['message']);
          _messages.add(message);
          notifyListeners();
          // ignore: empty_catches
        } catch (e) {}
      });
      // ignore: empty_catches
    } catch (e) {}
  }

  Future<void> disconnectFromChat() async {
    try {
      await chatController.disconnectFromChat();
    } catch (e) {
      throw e;
    }
  }
}
