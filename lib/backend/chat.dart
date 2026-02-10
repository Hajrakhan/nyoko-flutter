import 'dart:convert';
import 'dart:typed_data';

import 'package:http/src/response.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/models/unread_messages_model.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class ChatController {
  late WebSocketChannel channel;

  static Future<List<ChatModel>> getChats(
      {required int pageKey,
      required int pageSize,
      required String role}) async {
    try {
      final Response response;
      if (pageKey == null) {
        response = await ApiWrapper.get(
          '/chat/',
          isauthenticated: true,
        );
      } else {
        response = await ApiWrapper.get('/chat/$pageSize/$pageKey/?role=$role',
            isauthenticated: true);
      }
      if (response.statusCode == 200) {
        // final data = chatMessageModelFromJson(response.body);
        // return data;
        final data = json.decode(utf8.decode(response.bodyBytes));
        List<ChatModel> chats = [];
        for (var i = 0; i < data.length; i++) {
          ChatModel chat = ChatModel.fromJson(data[i]);
          if (chat.message != null) chats.add(chat);
        }
        return chats;
      } else {
        return [];
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<UnreadNotifications?> getUnreadMessagesCount() async {
    try {
      final Response response;
      response = await ApiWrapper.get(
        '/notification/unread_chats_and_notifications/',
        isauthenticated: true,
      );

      if (response.statusCode == 200) {
        UnreadNotifications unreadNotifications = UnreadNotifications.fromJson(
            json.decode(utf8.decode(response.bodyBytes)));
        return unreadNotifications;
      } else {
        null;
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<MessageModel> sendFileByWeb(
      Uint8List file, int chatId, bool isFile) async {
    try {
      final response;
      if (isFile == true) {
        response = await ApiWrapper.uploadImageByUint8('/chat/file/',
            isauthenticated: true,
            imagesBytes: file,
            body: {
              'chat_id': chatId.toString(),
            },
            fieldName: 'file',
            imageName: 'image_${DateTime.now().millisecondsSinceEpoch}.pdf',
            isFile: isFile);
      } else {
        response = await ApiWrapper.uploadImageByUint8('/chat/file/',
            isauthenticated: true,
            imagesBytes: file,
            body: {
              'chat_id': chatId.toString(),
            },
            fieldName: 'file',
            imageName: 'image_${DateTime.now().millisecondsSinceEpoch}.png');
      }
      if (response.statusCode == 201) {
        String m = await response.stream.bytesToString();
        Map<String, dynamic> map = json.decode(m);
        final message = MessageModel.fromJson(map);
        print(message.toString());
        return message;
      } else {
        String? m = await response.stream.bytesToString();
        Map map = json.decode(m!);
        if (map.containsKey('error')) {
          throw Exception(map["error"]);
        } else {
          throw Exception("Failed to send message. Try again");
        }
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<MessageModel> sendFile(String file, int chatId) async {
    try {
      final response = await ApiWrapper.becomeaPhotographer('/chat/file/',
          isauthenticated: true, body: {'chat_id': chatId, 'file': file});

      if (response.statusCode == 201) {
        String m = await response.stream.bytesToString();
        Map<String, dynamic> map = json.decode(m);
        final message = MessageModel.fromJson(map);
        return message;
      } else {
        String? m = await response.stream.bytesToString();
        Map map = json.decode(m);
        if (map.containsKey('error')) {
          throw Exception(map["error"]);
        } else {
          throw Exception("Failed to send message. Try again");
        }
      }
    } catch (e) {
      throw Exception(e);
    }
  }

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
        Chat chat = Chat.fromJson(data);
        final chatModel = ChatModel(chat: chat);
        return chatModel;
      } else {
        throw Exception('Failed to create chat');
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<MessageModel> sendMessage(Map message) async {
    try {
      final response = await ApiWrapper.post('/chat/message/',
          body: message, isauthenticated: true);
      if (response.statusCode == 201) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final message = MessageModel.fromJson(data);
        return message;
      } else {
        throw Exception('Failed to send message');
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  //conect to chat websocket
  Future<WebSocketChannel> connectToChat(int id) async {
    try {
      final response = await WebSocketWrapper.connect('/ws/chat/$id/');
      channel = response;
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

  Future<List<MessageModel>> getPaginatedMessages(
      int chatId, int take, int skip) async {
    try {
      final response = await ApiWrapper.get(
          '/chat/message/$take/$skip/$chatId/',
          isauthenticated: true);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        List<MessageModel> messages = [];
        for (var i = 0; i < data.length; i++) {
          try {
            MessageModel message = MessageModel.fromJson(data[i]);
            messages.add(message);
          } catch (e) {
            //skip the message
            continue;
          }
        }

        return messages;
      } else {
        throw Exception('Failed to get paginated messages');
      }
    } catch (e) {
      throw Exception(e);
    }
  }
}
