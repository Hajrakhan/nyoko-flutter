import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/chat.dart';

class ChatProvider with ChangeNotifier {
  ChatController chatController = ChatController();
  List<ChatModel> chats = [];
  List<ChatModel> paginatedChats = [];

  int? unreadMessageLength;
  List<Message> _messages = [];
  bool chatIsLoading = false;

  List<Message> get messages {
    return [..._messages];
  }

  List<ChatModel> get getChatList {
    return [...paginatedChats];
  }

  void addMessage(Message message) {
    // Check if the message ID is not already present in _messages list
    bool isMessagePresent = _messages.any((msg) => msg.id == message.id);

    // If message ID is not present, add it to the beginning of the list
    print('is message pre $isMessagePresent');
    if (!isMessagePresent) {
      _messages.insert(0, message);
      notifyListeners();
    }
  }

  void addChat(ChatModel chat) {
    chats.add(chat);
    notifyListeners();
  }

  void removeChat(ChatModel chat) {
    chats.remove(chat);
    notifyListeners();
  }

  //clear messages
  void clearMessages() {
    _messages = [];
    notifyListeners();
  }
  //constuctor for getting chats on start

  ChatProvider() {
    getPaginatedChats();
    // getChats();
  }
  //call this to get chats when consumer is built
  //this is called in the consumer dashboard
  Future<List<ChatModel>> getChats() async {
    try {
      chatIsLoading = true;
      await ChatController.getChats(null, null).then((value) => {
            chatIsLoading = false,
            if (chats != value) chats = value,
            chatIsLoading = false
          });
      notifyListeners();

      return chats;
    } catch (e) {
      rethrow;
    }
  }

  //call this to get chats when consumer is built
  //this is called in the consumer dashboard
  Future<List<ChatModel>> getPaginatedChats(
      {int? pageKey = 0, int? pageSize = 5}) async {
    try {
      chatIsLoading = true;
      await ChatController.getChats(pageKey, pageSize).then((value) => {
            chatIsLoading = false,
            if (chats != value) paginatedChats = value,
          });
      notifyListeners();

      return paginatedChats;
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
            final message = Message.fromJson(data['messages_past'][i]);
            _messages.add(message);

            notifyListeners();
          }
        } catch (e) {
          debugPrint(e.toString());
        }
        var newMessage = json.decode(event);
        if (newMessage['message'] != null) {
          final messageNew = Message.fromJson(newMessage['message']);
          print('new  chat connrect');
          addMessage(messageNew);
        }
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

  Future<void> seen(int id) async {
    try {
      _messages = messages;
      await chatController.markChatAsRead(id);
      chats[chats.indexWhere((element) => element.chat!.id == id)]
          .message!
          .seen = true;
      notifyListeners();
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
      // if (chats.indexWhere((element) => element.chat!.id == chatId) == -1) {
      //   await getChats();
      // }
      //now add the last message to the chat
      // paginatedChats[paginatedChats.indexWhere((element) => element.chat!.id == chatId)].message =
      // messageSent;
      //add message to the list of messages
      addMessage(messageSent);
    } catch (e) {
      rethrow;
    }
  }

  //create a new chat
  Future<ChatModel> createChat(int id, int u) async {
    try {
      ChatModel chat = await chatController.createChat(id, u);
      //if not already in chats
      if (chats.indexWhere((element) => element.chat!.id == chat.chat!.id) ==
          -1) {
        chats.add(chat);
      }
      return chat;
    } catch (e) {
      rethrow;
    }
  }

  emptyChat() {
    chats = [];

    notifyListeners();
  }
}
