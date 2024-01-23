import 'dart:convert';

import 'package:nyoko/models/user.dart';

List<BookmarkedUserModel> bookmarkedModelFromJson(String str) =>
    List<BookmarkedUserModel>.from(
        json.decode(str).map((x) => BookmarkedUserModel.fromJson(x)));

class BookmarkedUserModel {
  BookmarkedUserModel({
    required this.bookmarkedUser,
  });

  final UserModel? bookmarkedUser;

  factory BookmarkedUserModel.fromJson(Map<String, dynamic> json) =>
      BookmarkedUserModel(
        bookmarkedUser: json["bookmarked_user"] == null
            ? null
            : UserModel.fromMap(json["bookmarked_user"]),
      );
}
