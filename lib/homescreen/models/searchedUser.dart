// To parse this JSON data, do
//
//     final searchedUserModel = searchedUserModelFrom Map(jsonString);

import 'dart:convert';

class SearchedUserModel {
  SearchedUserModel(
      {this.photographer,
      this.bookingItems,
      this.minPrice,
      this.maxPrice,
      this.rating,
      this.isBookmarked,
      this.reviewCount});

  Photographer? photographer;
  List<BookingItem>? bookingItems;
  String? minPrice;
  String? maxPrice;
  double? rating;
  int? reviewCount;
  bool? isBookmarked = false;

  factory SearchedUserModel.fromJson(String str) =>
      SearchedUserModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory SearchedUserModel.fromMap(Map<String, dynamic> json) =>
      SearchedUserModel(
        photographer: json["photographer"] == null
            ? null
            : Photographer.fromMap(json["photographer"]),
        bookingItems: json["booking_items"] == null
            ? []
            : List<BookingItem>.from(
                json["booking_items"]!.map((x) => BookingItem.fromMap(x))),
        minPrice: json["min_price"],
        maxPrice: json["max_price"],
        rating: json["rating"]?.toDouble(),
        reviewCount: json["review_count"],
        isBookmarked: json["is_bookmarked"] ?? false,
      );

  Map<String, dynamic> toMap() => {
        "photographer": photographer?.toMap(),
        "booking_items": bookingItems == null
            ? []
            : List<dynamic>.from(bookingItems!.map((x) => x.toMap())),
        "min_price": minPrice,
        "max_price": maxPrice,
        "rating": rating,
        "is_bookmarked": isBookmarked,
      };
}

class BookingItem {
  BookingItem({
    this.id,
    this.name,
    this.catagoryId,
    this.photographerId,
    this.price,
    this.time,
    this.photos,
    this.description,
    this.coverImage,
  });

  int? id;
  String? name;
  int? catagoryId;
  int? photographerId;
  String? price;
  int? time;
  String? photos;
  String? description;
  String? coverImage;

  factory BookingItem.fromJson(String str) =>
      BookingItem.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory BookingItem.fromMap(Map<String, dynamic> json) => BookingItem(
        id: json["id"],
        name: json["name"],
        catagoryId: json["catagory_id"],
        photographerId: json["photographer_id"],
        price: json["price"],
        time: json["time"],
        photos: json["photos"],
        description: json["description"],
        coverImage: json["cover_image"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "catagory_id": catagoryId,
        "photographer_id": photographerId,
        "price": price,
        "time": time,
        "photos": photos,
        "description": description,
        "cover_image": coverImage,
      };
}

class Photographer {
  Photographer({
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

  factory Photographer.fromJson(String str) =>
      Photographer.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Photographer.fromMap(Map<String, dynamic> json) => Photographer(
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
        "date_birth": dateBirth?.toIso8601String(),
        "availability": availability,
        "published": published,
        "camera": camera,
        "warning": warning,
        "about": about,
        "data_verified": dataVerified,
      };
}
