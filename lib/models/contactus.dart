// To parse this JSON data, do
//
//     final contactUsModel = contactUsModelFromMap(jsonString);

import 'package:meta/meta.dart';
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
        name: json["name"] == null ? null : json["name"],
        email: json["email"] == null ? null : json["email"],
        subject: json["subject"] == null ? null : json["subject"],
        message: json["message"] == null ? null : json["message"],
      );

  Map<String, dynamic> toMap() => {
        "name": name == null ? null : name,
        "email": email == null ? null : email,
        "subject": subject == null ? null : subject,
        "message": message == null ? null : message,
      };
}
