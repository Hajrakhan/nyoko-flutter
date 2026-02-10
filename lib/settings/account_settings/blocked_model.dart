import 'dart:convert';

List<BlockedModel> blockedModelFromJson(String str) => List<BlockedModel>.from(
    json.decode(str).map((x) => BlockedModel.fromJson(x)));

String blockedModelToJson(List<BlockedModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class BlockedModel {
  int? id;
  Blocked? blockedUser;
  Blocked? blockedBy;
  String? reason;
  DateTime? dateCreated;
  DateTime? dateUpdated;

  BlockedModel({
    this.id,
    this.blockedUser,
    this.blockedBy,
    this.reason,
    this.dateCreated,
    this.dateUpdated,
  });

  factory BlockedModel.fromJson(Map<String, dynamic> json) => BlockedModel(
        id: json["id"],
        blockedUser: json["blocked_user"] == null
            ? null
            : Blocked.fromJson(json["blocked_user"]),
        blockedBy: json["blocked_by"] == null
            ? null
            : Blocked.fromJson(json["blocked_by"]),
        reason: json["reason"],
        dateCreated: json["date_created"] == null
            ? null
            : DateTime.parse(json["date_created"]),
        dateUpdated: json["date_updated"] == null
            ? null
            : DateTime.parse(json["date_updated"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "blocked_user": blockedUser?.toJson(),
        "blocked_by": blockedBy?.toJson(),
        "reason": reason,
        "date_created": dateCreated?.toIso8601String(),
        "date_updated": dateUpdated?.toIso8601String(),
      };
}

class Blocked {
  int? id;
  String? username;
  String? firstName;
  String? lastName;
  String? email;
  String? phone;
  int? currency;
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

  Blocked({
    this.id,
    this.username,
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.currency,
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

  factory Blocked.fromJson(Map<String, dynamic> json) => Blocked(
        id: json["id"],
        username: json["username"],
        firstName: json["first_name"],
        lastName: json["last_name"] ?? "",
        email: json["email"],
        phone: json["phone"],
        currency: json["currency"],
        languages: json["languages"],
        homeLocation: json["home_location"],
        gender: json["gender"],
        profilePhoto: json["profile_photo"],
        coverPhoto: json["cover_photo"],
        dateBirth: json["date_birth"] == null
            ? null
            : DateTime.parse(json["date_birth"]),
        availability: json["availability"],
        published: json["published"],
        camera: json["camera"],
        warning: json["warning"],
        about: json["about"],
        dataVerified: json["data_verified"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "username": username,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "currency": currency,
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
