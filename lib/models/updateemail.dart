// To parse this JSON data, do
//
//     final updateEmailModel = updateEmailModelFromMap(jsonString);

import 'dart:convert';

class UpdateEmailModel {
  UpdateEmailModel({
    this.currentPassword,
    this.newEmail,
  });

  String? currentPassword;
  String? newEmail;

  factory UpdateEmailModel.fromJson(String str) =>
      UpdateEmailModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory UpdateEmailModel.fromMap(Map<String, dynamic> json) =>
      UpdateEmailModel(
        currentPassword: json["current_password"],
        newEmail: json["new_email"],
      );

  Map<String, dynamic> toMap() => {
        "current_password": currentPassword,
        "new_email": newEmail,
      };
}
