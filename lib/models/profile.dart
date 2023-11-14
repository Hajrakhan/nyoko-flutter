import 'dart:convert';

var now = DateTime.now();

class ProfileModel {
  int? id;
  String? username;
  String firstName;
  String lastName;
  String gender;
  String? profileImage;
  String? coverImage;
  String languages;
  DateTime dateBirth;
  String homeLocation;
  String phone;
  String camera;
  String? email;
  String? role;
  bool? dataVerified;
  String about;

  ProfileModel({
    this.id,
    this.username,
    required this.firstName,
    required this.lastName,
    required this.gender,
    this.profileImage,
    this.coverImage,
    required this.languages,
    required this.dateBirth,
    required this.homeLocation,
    required this.phone,
    required this.camera,
    this.email,
    this.role,
    this.dataVerified,
    required this.about,
  });

  factory ProfileModel.fromJson(String str) =>
      ProfileModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ProfileModel.fromMap(Map<String, dynamic> json) => ProfileModel(
        id: json["id"],
        username: json["username"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        gender: json["gender"] ?? '',
        profileImage: json["profile_photo"] ?? '',
        coverImage: json["cover_photo"] ?? '',
        languages: json["languages"] ?? '',
        dateBirth: json["date_birth"] == null
            ? now
            : DateTime.parse(json["date_birth"]),
        // ignore: prefer_if_null_operators
        homeLocation: json["home_location"] ?? '',
        phone: json["phone"] ?? '',
        camera: json["camera"] ?? '',
        email: json["email"] ?? '',
        role: json["is_photographer"] ?? '',
        dataVerified: json["data_verified"] ?? false,
        about: json["about"] ?? '',
      );

  Map<String, dynamic> toMap() => {
        "first_name": firstName,
        "last_name": lastName,
        "gender": gender,
        "languages": languages,
        "date_birth": dateBirth.toIso8601String(),
        "home_location": homeLocation,
        "phone": phone,
        "camera": camera,
        "about": about,
      };
}
