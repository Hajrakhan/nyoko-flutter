// To parse this JSON data, do
//
//     final searchedModel = searchedModelFromMap(jsonString);

import 'package:meta/meta.dart';
import 'dart:convert';

class SearchedModel {
  SearchedModel({
    required this.bookingitem,
    required this.location,
    required this.rating,
  });

  Bookingitem bookingitem;
  List<Location> location;
  double rating;

  factory SearchedModel.fromJson(String str) =>
      SearchedModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory SearchedModel.fromMap(Map<String, dynamic> json) => SearchedModel(
        bookingitem: Bookingitem.fromMap(json["bookingitem"]),
        location: List<Location>.from(
            json["location"].map((x) => Location.fromMap(x))),
        rating: double.parse(json["rating"].toString()),
      );

  Map<String, dynamic> toMap() => {
        "bookingitem": bookingitem.toMap(),
        "location": List<dynamic>.from(location.map((x) => x.toMap())),
        "rating": rating,
      };
}

class Bookingitem {
  Bookingitem({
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

  factory Bookingitem.fromJson(String str) =>
      Bookingitem.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Bookingitem.fromMap(Map<String, dynamic> json) => Bookingitem(
        id: json["id"] ?? 0,
        name: json["name"] ?? '',
        catagoryId: json["catagory_id"] ?? 0,
        photographerId: json["photographer_id"] ?? 0,
        price: json["price"] ?? '',
        time: json["time"] ?? 0,
        photos: json["photos"] ?? '',
        description: json["description"] ?? '',
        coverImage: json["cover_image"] ?? '',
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

class Location {
  Location({
    required this.id,
    required this.bookingItem,
    required this.locationId,
    required this.address,
    this.lat,
    this.lng,
  });

  int id;
  int bookingItem;
  int locationId;
  String address;
  String? lat;
  String? lng;

  factory Location.fromJson(String str) => Location.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Location.fromMap(Map<String, dynamic> json) => Location(
        id: json["id"] ?? 0,
        bookingItem: json["booking_item"] ?? 0,
        locationId: json["location_id"] ?? 0,
        address: json["address"] ?? '',
        lat: json["lat"] ?? '',
        lng: json["lng"] ?? '',
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "booking_item": bookingItem,
        "location_id": locationId,
        "address": address,
        "lat": lat,
        "lng": lng,
      };
}
