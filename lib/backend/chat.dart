import 'dart:convert';

import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/chat.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/utils/api.dart';
import 'package:web_socket_channel/io.dart';

class ChatController {
  late IOWebSocketChannel channel;
  static Future<List<ChatModel>> getChats() async {
    final response = await ApiWrapper.get('/chat/', isauthenticated: true);
    if (response.statusCode == 200) {
      List<ChatModel> returnData = [];
      final data = json.decode(response.body);
      for (var i = 0; i < data.length; i++) {
        var chatUser = await UserData().getUserData(data[i]['chat']['user_id']);
        var chatPhotographer =
            await UserData().getUserData(data[i]['chat']['photographer_id']);
        data[i]['chat']['user_id'] = json.decode(chatUser);
        data[i]['chat']['photographer_id'] = json.decode(chatPhotographer);
        if (data[i]['last_message'] != null) {
          var lastMessageUser =
              await UserData().getUserData(data[i]['last_message']['user_id']);
          data[i]['last_message']['user_id'] = json.decode(lastMessageUser);
        }
        Chat chat = Chat.fromMap(data[i]['chat']);
        Message lastMessage = Message.fromMap(data[i]['last_message']);
        final chatModel = ChatModel(chat: chat, lastMessage: lastMessage);
        returnData.add(chatModel);
      }

      return returnData;
    } else {
      throw Exception('Failed to load chats');
    }
  }

  //send message
  Future<Message> sendMessage(Message message) async {
    final response = await ApiWrapper.post('/chat/message/',
        body: message.toMap(), isauthenticated: true);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      var user = await UserData().getUserData(data['user_id']);
      data['user_id'] = UserModel.fromMap(json.decode(user));
      final message = Message.fromMap(data);
      return message;
    } else {
      throw Exception('Failed to send message');
    }
  }

  //conect to chat websocket
  Future<IOWebSocketChannel> connectToChat(int id) async {
    final response = await WebSocketWrapper.connect('/ws/chat/$id/');
    channel = response;
    return response;
  }

  //disconnect from chat websocket
  Future<void> disconnectFromChat() async {
    final response = await WebSocketWrapper.close(channel);
    return response;
  }
}
