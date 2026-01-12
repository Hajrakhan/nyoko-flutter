import 'dart:convert';
import 'dart:math';

import 'package:qap/models/user.dart';

class PortfolioImage {
  PortfolioImage(
      {this.id,
      this.user,
      this.type,
      this.file,
      this.thumbnail,
      this.details,
      this.featured,
      this.tags,
      this.userModel,
      this.status,
      this.videoUrl,
      this.videoFile,
      this.dateAdded,
      this.location,
      this.metaData});

  int? id;
  String? status;
  final String? dateAdded;
  final String? location;
  int? user;
  UserModel? userModel;
  String? type;
  String? file;
  dynamic thumbnail;
  String? details;
  bool? featured;
  String? tags;
  final Map<String, dynamic>? metaData;
  String? videoUrl;
  String? videoFile;

  factory PortfolioImage.fromJson(String str) =>
      PortfolioImage.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory PortfolioImage.fromMap(Map<String, dynamic> json) => PortfolioImage(
        id: json["id"] is int? ? json["id"] : Random().nextInt(1000000),
        user: json["user"] == null
            ? null
            : json["user"] is int?
                ? json["user"]
                : null,
        userModel: json["user"] == null
            ? null
            : json["user"] is int
                ? null
                : UserModel.fromMap(json["user"]),
        type: json["type"],
        file: json["file"],
        thumbnail: json["thumbnail"],
        details: json["details"],
        featured: json["featured"],
        tags: json["tags"] is String? ? json["tags"] : "",
        status: json["status"],
        metaData: json["metadata"],
        videoUrl: json["video_url"],
        videoFile: json["video_file"],
        dateAdded: json["date_added"] ?? json["date_created"],
        location: json["location_name"] is String
            ? json["location_name"]
            : (json["location"] is String ? json["location"] : null),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "user": user,
        "type": type,
        "file": file,
        "thumbnail": thumbnail,
        "details": details,
        "featured": featured,
        "tags": tags,
      };
}
