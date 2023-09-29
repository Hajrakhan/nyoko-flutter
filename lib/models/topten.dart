import 'dart:convert';

class TopTenModel {
  String currency;
  String symbol;
  int rank = 0;
  double amount = 0;
  List<Datum> data;

  TopTenModel({
    required this.currency,
    required this.symbol,
    required this.rank,
    required this.amount,
    required this.data,
  });

  factory TopTenModel.fromJson(String str) =>
      TopTenModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory TopTenModel.fromMap(Map<String, dynamic> json) => TopTenModel(
        currency: json["currency"],
        symbol: json["symbol"],
        rank: json["rank"],
        amount: json["amount"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromMap(x))),
      );

  Map<String, dynamic> toMap() => {
        "currency": currency,
        "symbol": symbol,
        "rank": rank,
        "amount": amount,
        "data": List<dynamic>.from(data.map((x) => x.toMap())),
      };
}

class Datum {
  Photographer photographer;
  double amount;

  Datum({
    required this.photographer,
    required this.amount,
  });

  factory Datum.fromJson(String str) => Datum.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Datum.fromMap(Map<String, dynamic> json) => Datum(
        photographer: Photographer.fromMap(json["photographer"]),
        amount: json["amount"]?.toDouble(),
      );

  Map<String, dynamic> toMap() => {
        "photographer": photographer.toMap(),
        "amount": amount,
      };
}

class Photographer {
  int id;
  String username;
  String firstName;
  String lastName;
  String email;
  String phone;
  int currency;
  String languages;
  String homeLocation;
  String gender;
  String profilePhoto;
  String? coverPhoto;
  DateTime dateBirth;
  dynamic availability;
  bool published;
  String camera;
  int warning;
  String about;
  bool dataVerified;

  Photographer({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.currency,
    required this.languages,
    required this.homeLocation,
    required this.gender,
    required this.profilePhoto,
    required this.coverPhoto,
    required this.dateBirth,
    required this.availability,
    required this.published,
    required this.camera,
    required this.warning,
    required this.about,
    required this.dataVerified,
  });

  factory Photographer.fromJson(String str) =>
      Photographer.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Photographer.fromMap(Map<String, dynamic> json) => Photographer(
        id: json["id"],
        username: json["username"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        currency: json["currency"],
        languages: json["languages"],
        homeLocation: json["home_location"],
        gender: json["gender"],
        profilePhoto: json["profile_photo"],
        coverPhoto: json["cover_photo"],
        dateBirth: DateTime.parse(json["date_birth"]),
        availability: json["availability"],
        published: json["published"],
        camera: json["camera"],
        warning: json["warning"],
        about: json["about"],
        dataVerified: json["data_verified"],
      );

  Map<String, dynamic> toMap() => {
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
        "date_birth": dateBirth.toIso8601String(),
        "availability": availability,
        "published": published,
        "camera": camera,
        "warning": warning,
        "about": about,
        "data_verified": dataVerified,
      };
}
