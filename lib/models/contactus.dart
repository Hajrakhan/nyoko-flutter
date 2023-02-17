import 'dart:convert';

class ContactUsModel {
  ContactUsModel({
    required this.name,
    required this.email,
    required this.subject,
    required this.message,
  });

  String name;
  String email;
  String subject;
  String message;

  factory ContactUsModel.fromJson(String str) =>
      ContactUsModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ContactUsModel.fromMap(Map<String, dynamic> json) => ContactUsModel(
        // ignore: prefer_if_null_operators
        name: json["name"] == null ? null : json["name"],
        // ignore: prefer_if_null_operators
        email: json["email"] == null ? null : json["email"],
        // ignore: prefer_if_null_operators
        subject: json["subject"] == null ? null : json["subject"],
        // ignore: prefer_if_null_operators
        message: json["message"] == null ? null : json["message"],
      );

  Map<String, dynamic> toMap() => {
        // ignore: prefer_if_null_operators, unnecessary_null_comparison
        "name": name == null ? null : name,
        // ignore: prefer_if_null_operators, unnecessary_null_comparison
        "email": email == null ? null : email,
        // ignore: prefer_if_null_operators, unnecessary_null_comparison
        "subject": subject == null ? null : subject,
        // ignore: prefer_if_null_operators, unnecessary_null_comparison
        "message": message == null ? null : message,
      };
}
