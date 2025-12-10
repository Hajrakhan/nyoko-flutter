import 'dart:convert';

import 'package:qpc/models/packages.dart';
import 'package:qpc/models/user.dart';
import 'package:qpc/screens/feed-screen/feed-screen.dart';

class SubmissionsModel {
  SubmissionsModel({
    this.user,
    this.submissions,
  });

  UserModel? user;
  List<MySubmissionList>? submissions;

  factory SubmissionsModel.fromJson(String str) =>
      SubmissionsModel.fromMap(json.decode(str));

  factory SubmissionsModel.fromMap(Map<String, dynamic> json) =>
      SubmissionsModel(
        user: UserModel.fromMap(json["user"] ?? {}),
        submissions: json["submissions"] == null
            ? []
            : List<MySubmissionList>.from(
                json["submissions"].map((x) => MySubmissionList.fromMap(x))),
      );
}

class MySubmissionsModel {
  MySubmissionsModel({
    this.count,
    this.next,
    this.previous,
    this.results,
  });

  int? count;
  int? next;
  int? previous;
  List<MySubmissionList>? results;

  factory MySubmissionsModel.fromJson(String str) =>
      MySubmissionsModel.fromMap(json.decode(str));

  factory MySubmissionsModel.fromMap(Map<String, dynamic> json) =>
      MySubmissionsModel(
        count: json["count"] ?? 0,
        next: json["next"],
        previous: json["previous"],
        results: json["results"] == null
            ? []
            : List<MySubmissionList>.from(
                json["results"].map((x) => MySubmissionList.fromMap(x))),
      );
}

class MySubmissionList {
  MySubmissionList(
      {required this.id,
      required this.file,
      this.location,
      required this.status,
      required this.user,
      this.type,
      this.videoFile,
      this.videoUrl,
      this.dateCreated,
      this.locationName,
      this.locationId,
      this.thumbnail,
      this.thumbnailUrl,
      this.locationObject});

  int id;
  FeedImage file;
  int? location;
  Location? locationObject;
  String? locationName;
  String? locationId;
  String status;
  UserModel user;
  String? type;
  String? videoFile;
  String? videoUrl;
  String? dateCreated;
  String? thumbnail;
  String? thumbnailUrl;
  factory MySubmissionList.fromJson(String str) =>
      MySubmissionList.fromMap(json.decode(str));

  factory MySubmissionList.fromMap(Map<String, dynamic> json) =>
      MySubmissionList(
        id: json["id"] ?? 0,
        file: FeedImage.fromJson(json["file"] ?? {}),
        location: json["location"] is int ? json["location"] : null,
        locationObject: json["location"] is Map<String, dynamic>
            ? Location.fromMap(json["location"])
            : null,
        status: json["status"] ?? "",
        user: UserModel.fromMap(json["user"] ?? {}),
        type: json["type"] ?? "",
        videoFile: json["video_file"] ?? "",
        videoUrl: json["video_url"] ?? "",
        dateCreated: json["date_created"] ?? "",
        locationName: json["location_name"] ?? "",
        locationId: json["location_id"].toString() ?? "",
        thumbnail: json["thumbnail"] ?? "",
        thumbnailUrl: json["thumbnail_url"] ?? "",
      );
}
