import 'dart:convert';

class ProfileModel {
  int? id;
  String? username;
  String? firstName;
  String? lastName;
  String? gender;
  String? profileImage;
  String? coverImage;
  String? languages;
  DateTime? dateBirth;
  String? homeLocation;
  String? phone;
  String? camera;
  String? email;
  String? role;
  bool? dataVerified;
  String? about;
  String? equipment;
  bool? pdfAttached;
  bool? cardAttached;
  String? idCard;

  ProfileModel(
      {this.id,
      this.equipment,
      this.username,
      this.firstName,
      this.lastName,
      this.gender,
      this.profileImage,
      this.coverImage,
      this.languages,
      this.dateBirth,
      this.homeLocation,
      this.phone,
      this.camera,
      this.email,
      this.role,
      this.dataVerified,
      this.about,
      this.pdfAttached,
      this.idCard,
      this.cardAttached});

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
          ? null
          : DateTime.parse(json["date_birth"]),
      // ignore: prefer_if_null_operators
      homeLocation: json["home_location"] ?? '',
      phone: json["phone"] ?? '',
      camera: json["camera"] ?? '',
      email: json["email"] ?? '',
      role: json["is_photographer"] ?? '',
      dataVerified: json["data_verified"] ?? false,
      about: json["about"] ?? '',
      cardAttached: json["card_attached"],
      idCard: json["id_card"],
      pdfAttached: json["pdf_attached"]);

  Map<String, dynamic> toMap() => {
        "first_name": firstName,
        "last_name": lastName,
        "gender": gender,
        "languages": languages,
        "date_birth": dateBirth != null ? dateBirth!.toIso8601String() : null,
        "home_location": homeLocation,
        "phone": phone,
        "camera": camera,
        "about": about,
      };
}
