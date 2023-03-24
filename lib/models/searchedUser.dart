// To parse this JSON data, do
//
//     final searchedUserModel = searchedUserModelFromMap(jsonString);

import 'dart:convert';

import 'package:nyoko/models/user.dart';

class SearchedUserModel {
  SearchedUserModel({
    this.id,
    this.name,
    this.catagoryId,
    this.photographerId,
    this.price,
    this.time,
    this.photos,
    this.description,
    this.coverImage,
    this.profile,
    this.reviewsCount,
    this.averageRating,
    this.minPrice,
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
  UserModel? profile;
  int? reviewsCount;
  double? averageRating;
  String? minPrice;

  factory SearchedUserModel.fromJson(String str) =>
      SearchedUserModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory SearchedUserModel.fromMap(Map<String, dynamic> json) =>
      SearchedUserModel(
        id: json["id"],
        name: json["name"],
        catagoryId: json["catagory_id"],
        photographerId: json["photographer_id"],
        price: json["price"],
        time: json["time"],
        photos: json["photos"],
        description: json["description"],
        coverImage: json["cover_image"],
        profile:
            json["profile"] == null ? null : UserModel.fromMap(json["profile"]),
        reviewsCount: json["reviews_count"],
        averageRating: json["average_rating"],
        minPrice: json["min_price"],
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
        "profile": profile?.toMap(),
        "reviews_count": reviewsCount,
        "average_rating": averageRating,
        "min_price": minPrice,
      };
}
