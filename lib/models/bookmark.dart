import 'dart:convert';

import 'package:nyoko/models/user.dart';

class BookmarkedUserModel {
  BookmarkedUserModel({
    required this.bookmarkedUser,
  });

  final UserModel bookmarkedUser;

  factory BookmarkedUserModel.fromJson(String str) =>
      BookmarkedUserModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory BookmarkedUserModel.fromMap(Map<String, dynamic> json) =>
      BookmarkedUserModel(
        bookmarkedUser: UserModel.fromMap(json),
      );

  Map<String, dynamic> toMap() => {
        "bookmarked_user": bookmarkedUser,
      };
}
