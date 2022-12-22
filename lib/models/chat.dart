// To parse this JSON data, do
//
//     final chatModel = chatModelFromMap(jsonString);

import 'package:meta/meta.dart';
import 'dart:convert';

import 'package:nyoko/models/user.dart';

class ChatModel {
  ChatModel({
    required this.chat,
    required this.lastMessage,
  });

  Chat chat;
  Message lastMessage;

  factory ChatModel.fromJson(String str) => ChatModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ChatModel.fromMap(Map<String, dynamic> json) => ChatModel(
        chat: Chat.fromMap(json["chat"]),
        lastMessage: Message.fromMap(json["last_message"]),
      );

  Map<String, dynamic> toMap() => {
        "chat": chat.toMap(),
        "last_message": lastMessage.toMap(),
      };
}

class Chat {
  Chat({
    required this.id,
    required this.userId,
    required this.photographerId,
    required this.lastSeen,
    this.created,
    this.updated,
  });

  int id;
  UserModel userId;
  UserModel photographerId;
  DateTime lastSeen;
  DateTime? created;
  DateTime? updated;
  factory Chat.fromJson(String str) => Chat.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Chat.fromMap(Map<String, dynamic> json) => Chat(
        id: json["id"],
        userId: UserModel.fromMap(json["user_id"]),
        photographerId: UserModel.fromMap(json["photographer_id"]),
        lastSeen: DateTime.parse(json["last_seen"]),
        created:
            json["created"] == null ? null : DateTime.parse(json["created"]),
        updated:
            json["updated"] == null ? null : DateTime.parse(json["updated"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "user_id": userId,
        "photographer_id": photographerId,
        "last_seen": lastSeen.toIso8601String(),
      };
}

class Message {
  Message({
    required this.id,
    required this.chatId,
    required this.userId,
    required this.seen,
    required this.message,
    this.created,
    this.updated,
  });

  int id;
  int chatId;
  UserModel userId;
  bool seen;
  String message;
  DateTime? created;
  DateTime? updated;

  factory Message.fromJson(String str) => Message.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Message.fromMap(Map<String, dynamic> json) => Message(
        id: json["id"],
        chatId: json["chat_id"],
        userId: UserModel.fromMap(json["user_id"]),
        seen: json["seen"],
        message: json["message"],
        created:
            json["created"] == null ? null : DateTime.parse(json["created"]),
        updated:
            json["updated"] == null ? null : DateTime.parse(json["updated"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "chat_id": chatId,
        "user_id": userId,
        "seen": seen,
        "message": message,
      };
}
