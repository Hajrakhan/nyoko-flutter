import 'dart:convert';

class FeedbackModel {
  FeedbackModel({
    required this.name,
    required this.email,
    required this.subject,
    required this.message,
  });

  String name;
  String email;
  String subject;
  String message;

  factory FeedbackModel.fromJson(String str) =>
      FeedbackModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory FeedbackModel.fromMap(Map<String, dynamic> json) => FeedbackModel(
        // ignore: unnecessary_null_comparison, prefer_if_null_operators
        name: json["name"] == null ? null : json["name"],
        // ignore: unnecessary_null_comparison, prefer_if_null_operators
        email: json["email"] == null ? null : json["email"],
        // ignore: unnecessary_null_comparison, prefer_if_null_operators
        subject: json["subject"] == null ? null : json["subject"],
        // ignore: unnecessary_null_comparison, prefer_if_null_operators
        message: json["message"] == null ? null : json["message"],
      );

  Map<String, dynamic> toMap() => {
        // ignore: unnecessary_null_comparison, prefer_if_null_operators
        "name": name == null ? null : name,
        // ignore: unnecessary_null_comparison, prefer_if_null_operators
        "email": email == null ? null : email,
        // ignore: unnecessary_null_comparison, prefer_if_null_operators
        "subject": subject == null ? null : subject,
        // ignore: unnecessary_null_comparison, prefer_if_null_operators
        "message": message == null ? null : message,
      };
}
