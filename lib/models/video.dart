import 'dart:convert';
import 'package:qpc/models/user.dart';

class VideoModel {
  VideoModel({
    required this.id,
    required this.user,
    this.videoFile,
    required this.videoUrl,
    this.thumbnail,
    this.thumbnailUrl,
    this.title,
    this.description,
    required this.duration,
    required this.fileSize,
    this.metadata,
    required this.viewsCount,
    required this.isActive,
    required this.dateCreated,
    required this.dateUpdated,
  });

  int id;
  UserModel user;
  String? videoFile;
  String videoUrl;
  String? thumbnail;
  String? thumbnailUrl;
  String? title;
  String? description;
  double duration;
  int fileSize;
  VideoMetadata? metadata;
  int viewsCount;
  bool isActive;
  String dateCreated;
  String dateUpdated;

  factory VideoModel.fromJson(String str) =>
      VideoModel.fromMap(json.decode(str));

  factory VideoModel.fromMap(Map<String, dynamic> json) => VideoModel(
        id: json["id"] ?? 0,
        user: UserModel.fromMap(json["user"] ?? {}),
        videoFile: json["video_file"],
        videoUrl: json["video_url"] ?? "",
        thumbnail: json["thumbnail"],
        thumbnailUrl: json["thumbnail_url"],
        title: json["title"],
        description: json["description"],
        duration: (json["duration"] ?? 0).toDouble(),
        fileSize: json["file_size"] ?? 0,
        metadata: json["metadata"] != null
            ? VideoMetadata.fromMap(json["metadata"])
            : null,
        viewsCount: json["views_count"] ?? 0,
        isActive: json["is_active"] ?? true,
        dateCreated: json["date_created"] ?? "",
        dateUpdated: json["date_updated"] ?? "",
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "user": user.toMap(),
        "video_file": videoFile,
        "video_url": videoUrl,
        "thumbnail": thumbnail,
        "thumbnail_url": thumbnailUrl,
        "title": title,
        "description": description,
        "duration": duration,
        "file_size": fileSize,
        "metadata": metadata?.toMap(),
        "views_count": viewsCount,
        "is_active": isActive,
        "date_created": dateCreated,
        "date_updated": dateUpdated,
      };
}

class VideoMetadata {
  VideoMetadata({
    this.width,
    this.height,
    this.codec,
  });

  int? width;
  int? height;
  String? codec;

  factory VideoMetadata.fromMap(Map<String, dynamic> json) => VideoMetadata(
        width: json["width"],
        height: json["height"],
        codec: json["codec"],
      );

  Map<String, dynamic> toMap() => {
        "width": width,
        "height": height,
        "codec": codec,
      };
}


