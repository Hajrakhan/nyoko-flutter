import 'dart:convert';

class NotificationModel {
  NotificationModel(
      {required this.id,
      this.userId,
      this.title,
      this.description,
      this.read,
      this.url,
      this.type,
      this.created,
      this.updated,
      this.forRole});

  int id;
  int? userId;
  String? title;
  String? description;
  bool? read;
  String? url;
  String? type;
  DateTime? created;
  DateTime? updated;
  String? forRole;

  factory NotificationModel.fromJson(String str) =>
      NotificationModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory NotificationModel.fromMap(Map<String, dynamic> json) =>
      NotificationModel(
          id: json["id"] ?? 0,
          userId: json["user_id"] ?? 0,
          title: json["title"] ?? "",
          description: json["description"] ?? "",
          read: json["read"] ?? false,
          url: json["url"] ?? "",
          type: json["type"] ?? "",
          created: DateTime.parse(json["created"] ?? "2021-01-01"),
          updated: DateTime.parse(json["updated"] ?? "2021-01-01"),
          forRole: json['for_role']);

  Map<String, dynamic> toMap() => {
        "id": id,
        "user_id": userId,
        "title": title,
        "description": description,
        "read": read,
        "url": url,
        "type": type,
        "created": created!.toIso8601String(),
        "updated": updated!.toIso8601String(),
      };
}
