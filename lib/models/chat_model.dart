import 'dart:convert';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/notifications/screens/messages/messaging-app.dart';

List<ChatModel> chatMessageModelFromJson(String str) =>
    List<ChatModel>.from(json.decode(str).map((x) => ChatModel.fromJson(x)));

String chatMessageModelToJson(List<ChatModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ChatModel {
  Chat? chat;
  MessageModel? message;

  ChatModel({
    this.chat,
    this.message,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) => ChatModel(
        chat: json["chat"] == null ? null : Chat.fromJson(json["chat"]),
        message: json["last_message"] == null
            ? null
            : MessageModel.fromJson(
                json["last_message"],
              ),
      );

  Map<String, dynamic> toJson() => {
        "chat": chat?.toJson(),
        "last_message": message?.toJson(),
      };
}
// class ChatModel {
//   ChatModel({
//     this.chat,
//     this.message,
//   });

//   Chat? chat;
//   Message? message;

//   factory ChatModel.fromJson(String str) => ChatModel.fromMap(json.decode(str));

//   String toJson() => json.encode(toMap());

//   factory ChatModel.fromMap(Map<String, dynamic> json) => ChatModel(
//         chat: json["chat"] == null ? null : Chat.fromMap(json["chat"]),
//         message: json["last_message"] == null
//             ? null
//             : Message.fromMap(json["last_message"]),
//       );

//   Map<String, dynamic> toMap() => {
//         "chat": chat?.toMap(),
//         "last_message": message?.toMap(),
//       };
// }

class Chat {
  Chat({
    required this.id,
    this.userId,
    this.photographerId,
    this.lastSeen,
    this.created,
    this.updated,
  });

  int id;
  ErId? userId;
  ErId? photographerId;
  DateTime? lastSeen;
  DateTime? created;
  DateTime? updated;

  // factory Chat.fromJs,on(String str) => Chat.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Chat.fromJson(Map<String, dynamic> json) => Chat(
        id: json["id"],
        userId: json["user_id"] == null ? null : ErId.fromMap(json["user_id"]),
        photographerId: json["photographer_id"] == null
            ? null
            : ErId.fromMap(json["photographer_id"]),
        lastSeen: json["last_seen"] == null
            ? null
            : DateTime.parse(json["last_seen"]),
        created:
            json["created"] == null ? null : DateTime.parse(json["created"]),
        updated:
            json["updated"] == null ? null : DateTime.parse(json["updated"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "user_id": userId?.toMap(),
        "photographer_id": photographerId?.toMap(),
        "last_seen": lastSeen?.toIso8601String(),
        "created": created?.toIso8601String(),
        "updated": updated?.toIso8601String(),
      };
}

class ErId {
  ErId({
    this.id,
    this.username,
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.currency,
    this.languages,
    this.profilePhoto,
    this.coverPhoto,
    this.dateBirth,
  });

  int? id;
  String? username;
  String? firstName;
  String? lastName;
  String? email;
  String? phone;
  int? currency;
  String? languages;
  String? profilePhoto;
  String? coverPhoto;
  DateTime? dateBirth;

  factory ErId.fromJson(String str) => ErId.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ErId.fromMap(Map<String, dynamic> json) => ErId(
        id: json["id"],
        username: json["username"],
        firstName: json["first_name"],
        lastName: json["last_name"] ?? "",
        email: json["email"],
        phone: json["phone"],
        currency: json["currency"],
        languages: json["languages"],
        profilePhoto: json["profile_photo"],
        coverPhoto: json["cover_photo"],
        dateBirth: json["date_birth"] == null
            ? null
            : DateTime.parse(json["date_birth"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "username": username,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "currency": currency,
        "languages": languages,
        "profile_photo": profilePhoto,
        "cover_photo": coverPhoto,
        "date_birth": dateBirth?.toIso8601String(),
      };
}

class MessageModel {
  MessageModel(
      {this.id,
      this.chatId,
      this.userId,
      this.seen,
      this.seenByUser,
      this.message,
      this.created,
      this.updated,
      this.latlng,
      this.bookingModel,
      this.fileMessage,
      this.file,
      this.type});

  int? id;
  int? chatId;
  ErId? userId;
  bool? seen;
  bool? seenByUser;
  String? message;
  DateTime? created;
  DateTime? updated;
  BookingModel? bookingModel;
  FileMessage? fileMessage;
  String? type;
  LatLng? latlng;
  String toJson() => json.encode(toMap());
  String? file;

  factory MessageModel.fromJson(
    Map<String, dynamic> json,
  ) =>
      MessageModel(
        id: json["id"],
        type: json['type'] != null ? json["type"] : json["file_type"],
        latlng: json["type"] == "location"
            ? json["message"].split(',').length == 2
                ? LatLng(double.parse(json["message"].split(',')[0]),
                    double.parse(json["message"].split(',')[1]))
                : null
            : null,
        chatId: json["chat_id"],
        userId: json["user_id"] == null ? null : ErId.fromMap(json["user_id"]),
        bookingModel: json["data"] == null
            ? null
            : messageTypeBookings.contains(json["type"])
                ? BookingModel.fromMap(json["data"])
                : null,
        fileMessage: json["data"] == null
            ? null
            : messageDocTypes.contains(json["type"]) ||
                    messageImageTypes.contains(json["type"])
                ? FileMessage.fromJson(json["data"])
                : null,
        file: json["file_type"] == 'pdf' ? json["file"] : null,
        seen: json["seen"],
        seenByUser: json["seen_by_user"],
        message: json["message"],
        created:
            json["created"] == null ? null : DateTime.parse(json["created"]),
        updated:
            json["updated"] == null ? null : DateTime.parse(json["updated"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "chat_id": chatId,
        "user_id": userId?.toMap(),
        "seen": seen,
        "seen_by_user": seenByUser,
        "message": message,
        "created": created?.toIso8601String(),
        "updated": updated?.toIso8601String(),
        "type": type,
      };
}

class FileMessage {
  FileMessage({this.id, this.chatId, this.userId, this.file, this.fileType});

  int? id;
  int? chatId;
  ErId? userId;
  String? fileType;
  String? file;
  String toJson() => json.encode(toMap());

  factory FileMessage.fromJson(Map<String, dynamic> json) => FileMessage(
      id: json["id"],
      chatId: json["chat_id"],
      fileType: json["file_type"],
      userId: json["user_id"] == null ? null : ErId.fromMap(json["user_id"]),
      // file: json["file"]
      file: json["file"]);

  Map<String, dynamic> toMap() => {
        "id": id,
        "chat_id": chatId,
        "user_id": userId?.toMap(),
        "file": file,
      };
}
