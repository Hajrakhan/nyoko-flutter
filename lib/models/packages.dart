// To parse this JSON data, do
//
//     final packageModel = packageModelFromMap(jsonString);

import 'dart:convert';
import 'package:nyoko/not-used-screen/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/portfolio-images.dart';
import 'package:nyoko/models/user.dart';

class PackageModel {
  PackageModel({
    this.bookingItem,
    this.location,
  });

  BookingItem? bookingItem;
  List<Location>? location;
  factory PackageModel.fromJson(String str) =>
      PackageModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory PackageModel.fromMap(Map<String, dynamic> json) => PackageModel(
        bookingItem: BookingItem.fromMap(json["booking_item"]),
        location: List<Location>.from(
            json["location"].map((x) => Location.fromMap(x))),
      );

  Map<String, dynamic> toMap() => {
        "booking_item": bookingItem?.toMap(),
        "location": List<dynamic>.from(location!.map((x) => x.toMap())),
      };
}

class BookingItem {
  BookingItem(
      {this.id,
      this.name,
      this.catagoryId,
      this.photographerId,
      this.time,
      this.priceindigit,
      this.photos,
      this.description,
      this.price,
      this.coverImage,
      this.catagory,
      this.portfolioImages});

  int? id;
  String? name;
  int? catagoryId;
  UserModel? photographerId;
  String? price;
  int? time;
  String? priceindigit;
  String? photos;
  String? description;
  String? coverImage;
  BookingCatagory? catagory;

  List<PortfolioImage>? portfolioImages;

  factory BookingItem.fromJson(String str) =>
      BookingItem.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory BookingItem.fromMap(Map<String, dynamic> json) => BookingItem(
      id: json["id"],
      name: json["name"],
      catagoryId: json["catagory_id"],
      catagory: BookingCatagory.fromMap(json['catagory']),
      price: json["price"],
      time: json["time"],
      priceindigit: json["priceindigit"].toString(),
      photographerId: json["photographer"] == null
          ? null
          : UserModel.fromMap(json["photographer"]),
      photos: json["photos"],
      description: json["description"],
      coverImage: json["cover_image"],
      portfolioImages: List<PortfolioImage>.from(
          json["related_images"].map((item) => PortfolioImage.fromMap(item))));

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
    this.id,
    this.bookingItem,
    this.locationId,
    this.address,
    this.lat,
    this.lng,
  });

  int? id;
  int? bookingItem;
  int? locationId;
  String? address;
  String? lat;
  String? lng;

  factory Location.fromJson(String str) => Location.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Location.fromMap(Map<String, dynamic> json) => Location(
        id: json["id"],
        bookingItem: json["booking_item"],
        locationId: json["location_id"],
        address: json["address"],
        lat: json["lat"],
        lng: json["lng"],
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

class CreateBookingItem {
  CreateBookingItem(
      {required this.name,
      required this.catagoryId,
      required this.price,
      required this.time,
      required this.photos,
      required this.description,
      required this.coverImage,
      required this.locations,
      required this.portfolioImages});

  String name;
  int catagoryId;
  String price;
  int time;
  String photos;
  String description;
  String? coverImage;
  List<int> locations;
  List<dynamic> portfolioImages;

  Map<String, dynamic> toMap() => {
        "name": name,
        "catagory_id": catagoryId.toString(),
        "price": price.toString(),
        "time": time.toString(),
        "photos": photos,
        "description": description,
        "cover_image": coverImage,
        "location_ids": locations,
        "related_images": portfolioImages.join(',')
      };

  factory CreateBookingItem.fromMap(Map<String, dynamic> json) =>
      CreateBookingItem(
        name: json["name"],
        catagoryId: json["catagory_id"],
        price: json["price"],
        time: json["time"],
        photos: json["photos"],
        description: json["description"],
        coverImage: json["cover_image"],
        locations: List<int>.from(json["location_ids"].map((x) => x)),
        portfolioImages: List<int>.from(json["related_images"].map((x) => x)),
      );

  String toJson() => json.encode(toMap());
}

class UpdateBookingItem {
  UpdateBookingItem(
      {required this.id,
      required this.name,
      required this.catagoryId,
      required this.price,
      required this.time,
      required this.photos,
      required this.description,
      this.coverImage,
      required this.portfolioImages});

  int id;
  String name;
  int catagoryId;
  List<dynamic> portfolioImages;

  String price;
  int time;
  String photos;
  String description;
  String? coverImage;
  Map<String, dynamic> toMap() => {
        "id": id.toString(),
        "name": name,
        "catagory_id": catagoryId.toString(),
        "price": price.toString(),
        "time": time.toString(),
        "photos": photos.toString(),
        "description": description,
        "cover_image": coverImage,
        "related_images": portfolioImages.toSet().join(',')
      };

  factory UpdateBookingItem.fromMap(Map<String, dynamic> json) =>
      UpdateBookingItem(
        id: json["id"],
        name: json["name"],
        catagoryId: json["catagory_id"],
        price: json["price"],
        time: json["time"],
        photos: json["photos"],
        description: json["description"],
        coverImage: json["cover_image"],
        portfolioImages: List<int>.from(json["related_images"].map((x) => x)),
      );

  String toJson() => json.encode(toMap());
}
