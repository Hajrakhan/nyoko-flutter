// To parse this JSON data, do
//
//     final announcementModel = announcementModelFromMap(jsonString);

import 'dart:convert';

class AnnouncementModel {
  AnnouncementModel({
    this.id,
    this.title,
    this.featuredImage,
    this.description,
    this.url,
    this.created,
    this.updated,
  });

  final int? id;
  final String? title;
  final String? featuredImage;
  final String? description;
  final String? url;
  final DateTime? created;
  final DateTime? updated;

  factory AnnouncementModel.fromJson(String str) =>
      AnnouncementModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory AnnouncementModel.fromMap(Map<String, dynamic> json) =>
      AnnouncementModel(
        id: json["id"],
        title: json["title"],
        featuredImage: json["featured_image"],
        description: json["description"],
        url: json["url"],
        created: DateTime.parse(json["created"]),
        updated: DateTime.parse(json["updated"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "title": title,
        "featured_image": featuredImage,
        "description": description,
        "url": url,
        "created": created?.toIso8601String(),
        "updated": updated?.toIso8601String(),
      };
}
