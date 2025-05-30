import 'dart:convert';

import 'package:nyoko/models/user.dart';

List<BookmarkedUserModel> bookmarkedModelFromJson(String str) =>
    List<BookmarkedUserModel>.from(
        json.decode(str).map((x) => BookmarkedUserModel.fromJson(x)));

class BookmarkedUserModel {
  BookmarkedUserModel(
      {required this.count,
      required this.next,
      required this.previous,
      required this.results});

  int? count;
  String? next;
  String? previous;
  List<LikedPhotoResponseModel>? results;

  factory BookmarkedUserModel.fromJson(Map<String, dynamic> json) =>
      BookmarkedUserModel(
        count: json["count"],
        next: json["next"],
        previous: json["previous"],
        results: json["results"],
      );
}

class LikedPhotoResponseModel {
  LikedPhotoResponseModel(
      {required this.id,
      required this.user,
      required this.picture,
      required this.dateCreated});

  int? id;
  int? user;
  PictureModel? picture;
  String? dateCreated;

  factory LikedPhotoResponseModel.fromJson(Map<String, dynamic> json) =>
      LikedPhotoResponseModel(
        id: json["id"],
        user: json["user"],
        picture: json["picture"],
        dateCreated: json["date_created"],
      );
}

class PictureModel {
  PictureModel(
      {required this.id,
      required this.user,
      required this.type,
      required this.file});

  int? id;
  int? user;
  String? type;
  String? file;

  factory PictureModel.fromJson(Map<String, dynamic> json) => PictureModel(
        id: json["id"],
        user: json["user"],
        type: json["type"],
        file: json["file"],
      );
}
