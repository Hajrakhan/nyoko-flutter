import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/chat.dart';

class ChatProvider with ChangeNotifier {
  ChatController chatController = ChatController();
  List<ChatModel> _chats = [];
  List<Message> _messages = [];
  bool chatIsLoading = false;
  List<ChatModel> get chats {
    //sort chats by last message
    _chats.sort((a, b) => b.message!.created!.compareTo(a.message!.created!));
    return [..._chats];
  }

  List<Message> get messages {
    return [..._messages];
  }

  void addMessage(Message message) {
    //add at the beginning of the list
    _messages.insert(0, message);
    notifyListeners();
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
      chatIsLoading = true;
      final chats = await ChatController.getChats();
      _chats = [];
      for (var i = 0; i < chats.length; i++) {
        _chats.add(chats[i]);
      }
      chatIsLoading = false;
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
        try {
          final data = json.decode(event);
          for (var i = 0; i < data['messages_past'].length; i++) {
            final message = Message.fromMap(data['messages_past'][i]);
            _messages.add(message);

            notifyListeners();
          }
        } catch (e) {}
        var newMessage = json.decode(event);
        final messageNew = Message.fromMap(newMessage['message']);
        addMessage(messageNew);
      });
      // ignore: empty_catches
    } catch (e) {}
  }

  Future<void> disconnectFromChat() async {
    try {
      await chatController.disconnectFromChat();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendMessage(Message message) async {
    try {
      await chatController.sendMessage(message).then((value) => {
            //update last message
            message = value,
            _chats[_chats.indexWhere(
                    (element) => element.chat!.id == message.chatId)]
                .message = message,
            notifyListeners()
          });
    } catch (e) {
      rethrow;
    }
  }

  //create a new chat
  Future<void> createChat(int id, int u) async {
    try {
      await chatController.createChat(id, u).then((value) => {
            //add chat to the list
            sendMessage(Message(
                chatId: value.chat?.id, message: "Started a Conversation")),
            _chats.add(value),
            notifyListeners()
          });
    } catch (e) {
      rethrow;
    }
  }
}
