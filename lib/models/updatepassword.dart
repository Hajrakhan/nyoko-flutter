import 'dart:convert';

class UpdatePasswordModel {
  UpdatePasswordModel({
    required this.newPassword,
    required this.reNewPassword,
    required this.currentPassword,
  });

  String newPassword;
  String reNewPassword;
  String currentPassword;

  factory UpdatePasswordModel.fromJson(String str) =>
      UpdatePasswordModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory UpdatePasswordModel.fromMap(Map<String, dynamic> json) =>
      UpdatePasswordModel(
        newPassword: json["new_password"],
        reNewPassword: json["re_new_password"],
        currentPassword: json["current_password"],
      );

  Map<String, dynamic> toMap() => {
        "new_password": newPassword,
        "re_new_password": reNewPassword,
        "current_password": currentPassword,
      };
}
