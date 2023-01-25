// To parse this JSON data, do
//
//     final userModel = userModelFromMap(jsonString);

import 'dart:convert';

class UserModel {
  UserModel({
    this.id,
    this.username,
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.languages,
    this.homeLocation,
    this.gender,
    this.profilePhoto,
    this.coverPhoto,
    this.dateBirth,
    this.availability,
    this.published,
    this.camera,
    this.warning,
    this.about,
    this.dataVerified,
  });
  int? id;
  String? username;
  String? firstName;
  String? lastName;
  String? email;
  String? phone;
  String? languages;
  String? homeLocation;
  String? gender;
  String? profilePhoto;
  String? coverPhoto;
  DateTime? dateBirth;
  dynamic availability;
  bool? published;
  String? camera;
  int? warning;
  String? about;
  bool? dataVerified;

  factory UserModel.fromJson(String str) => UserModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory UserModel.fromMap(Map<String, dynamic> json) => UserModel(
        id: json["id"] ?? 0,
        username: json["username"] ?? '',
        firstName: json["first_name"] ?? '',
        lastName: json["last_name"] ?? '',
        email: json["email"] ?? '',
        phone: json["phone"] ?? '',
        languages: json["languages"] ?? '',
        homeLocation: json["home_location"] ?? '',
        gender: json["gender"] ?? '',
        profilePhoto: json["profile_photo"] ?? '',
        coverPhoto: json["cover_photo"] ?? '',
        dateBirth: DateTime.parse(json["date_birth"] ?? '1970-01-01'),
        availability: json["availability"] ?? '',
        published: json["published"] ?? false,
        camera: json["camera"] ?? '',
        warning: json["warning"] ?? 0,
        about: json["about"] ?? '',
        dataVerified: json["data_verified"] ?? false,
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "username": username,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "languages": languages,
        "home_location": homeLocation,
        "gender": gender,
        "profile_photo": profilePhoto,
        "cover_photo": coverPhoto,
        "date_birth": dateBirth?.toIso8601String(),
        "availability": availability,
        "published": published,
        "camera": camera,
        "warning": warning,
        "about": about,
        "data_verified": dataVerified,
      };
}
