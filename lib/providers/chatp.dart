import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/chat.dart';

class ChatProvider with ChangeNotifier {
  ChatController chatController = ChatController();
  List<ChatModel> _chats = [];
  List<Message> _messages = [];
  bool chatIsLoading = false;

  List<ChatModel> chats() {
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
  //constuctor for getting chats on start

  ChatProvider() {
    getChats();
  }
  //call this to get chats when consumer is built
  //this is called in the consumer dashboard
  Future<void> getChats() async {
    try {
      chatIsLoading = true;
      await ChatController.getChats().then((value) => {
            chatIsLoading = false,
            if (_chats != value) _chats = value,
          });
      _chats.sort((a, b) => b.message!.created!.compareTo(a.message!.created!));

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
        if (newMessage['message'] != null) {
          final messageNew = Message.fromMap(newMessage['message']);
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
      chats()[_chats.indexWhere((element) => element.chat!.id == id)]
          .message!
          .seen = true;
      notifyListeners();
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
  Future<ChatModel> createChat(int id, int u) async {
    try {
      ChatModel chat = await chatController.createChat(id, u);
      //if not already in chats
      if (_chats.indexWhere((element) => element.chat!.id == chat.chat!.id) ==
          -1) {
        _chats.add(chat);
      }
      return chat;
    } catch (e) {
      rethrow;
    }
  }

  emptyChat() {
    _chats = [];

    notifyListeners();
  }

  @override
  void dispose() {
    _chats = [];
    // TODO: implement dispose
    super.dispose();
  }
}
