import 'dart:convert';

import 'package:nyoko/models/user.dart';

AdminUsers adminUsersFromJson(String str) =>
    AdminUsers.fromJson(json.decode(str));

class AdminUsers {
  int? count;
  int? next;

  List<UserModel>? results;

  AdminUsers({this.count, this.results, this.next});

  factory AdminUsers.fromJson(Map<String, dynamic> json) {
    return AdminUsers(
      count: json['count'],
      next: json['next'],
      results: List<UserModel>.from(
          json["results"]!.map((x) => UserModel.fromMap(x))),
    );
  }
}
