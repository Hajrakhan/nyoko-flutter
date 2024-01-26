import 'dart:convert';

import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/chat.dart';
import 'package:web_socket_channel/io.dart';

class ChatController {
  late IOWebSocketChannel channel;
  static Future<List<ChatModel>> getChats() async {
    try {
      final response =
          await ApiWrapper.get('/chat/14/0', isauthenticated: true);
      if (response.statusCode == 200) {
        List<ChatModel> returnData = [];

        final data = jsonDecode(utf8.decode(response.bodyBytes));
        for (var i = 0; i < data.length; i++) {
          Chat chat = Chat.fromMap(data[i]['chat']);
          //if last message is null
          if (data[i]['last_message'] == null) {
            final chatModel = ChatModel(chat: chat, message: null);
            returnData.add(chatModel);
            continue;
          }
          Message lastMessage = Message.fromMap(data[i]['last_message']);
          final chatModel = ChatModel(chat: chat, message: lastMessage);
          returnData.add(chatModel);
        }

        return returnData;
      } else {
        throw Exception('Failed to load chats');
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  //create a chat
  /// {
//   "user_id": 0,
//   "photographer_id": 0
// }
  Future<ChatModel> createChat(int id, int? u) async {
    try {
      final response = await ApiWrapper.post('/chat/',
          body: {
            'photographer_id': id,
            'user_id': u,
          },
          isauthenticated: true);
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        Chat chat = Chat.fromMap(data);
        final chatModel = ChatModel(chat: chat);
        return chatModel;
      } else {
        throw Exception('Failed to create chat');
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<Message> sendMessage(Message message) async {
    try {
      final response = await ApiWrapper.post('/chat/message/',
          body: message.toMap(), isauthenticated: true);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final message = Message.fromMap(data);
        return message;
      } else {
        throw Exception('Failed to send message');
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  //conect to chat websocket
  Future<IOWebSocketChannel> connectToChat(int id) async {
    try {
      print('connecting to chat $id');
      final response = await WebSocketWrapper.connect('/ws/chat/$id/');
      channel = response;
      print(channel.stream);
      return response;
    } catch (e) {
      throw Exception(e);
    }
  }

  //disconnect from chat websocket
  Future<void> disconnectFromChat() async {
    try {
      final response = await WebSocketWrapper.close(channel);
      return response;
    } catch (e) {
      throw Exception(e);
    }
  }

  //mark chat as read
  Future<void> markChatAsRead(int id) async {
    try {
      final response = await ApiWrapper.post('/chat/seen/',
          body: {'read': true, 'chat_id': id}, isauthenticated: true);
      if (response.statusCode == 200) {
        return;
      } else {
        throw Exception('Failed to mark chat as read');
      }
    } catch (e) {
      throw Exception(e);
    }
  }
  // //create chat
  // static Future<ChatModel> createChat(int id) async {
  //   final response = await ApiWrapper.post('/chat/', body: {'id': id});
  //   if (response.statusCode == 200) {
  //     final data = jsonDecode(utf8.decode(response.bodyBytes));
  //     Chat chat = Chat.fromMap(data['chat']);
  //     Message message = Message.fromMap(data['message']);
  //     final chatModel = ChatModel(chat: chat, message: message);
  //     return chatModel;
  //   } else {
  //     throw Exception('Failed to create chat');
  //   }
  // }
}
