import 'dart:convert';
import 'package:nyoko/models/bookings.dart';

List<PackageModel> packageModelFromJson(String str) => List<PackageModel>.from(
    json.decode(str).map((x) => PackageModel.fromJson(x)));

class PackageModel {
  int? id;
  String? name;
  BookingCatagory? catagoryId;
  int? photographerId;
  String? price;
  int? time;
  String? photos;
  String? description;
  String? coverImage;
  List<Location>? locationBooking;
  double? priceindigit;

  PackageModel({
    this.id,
    this.name,
    this.catagoryId,
    this.photographerId,
    this.price,
    this.time,
    this.photos,
    this.description,
    this.coverImage,
    this.locationBooking,
    this.priceindigit,
  });

  factory PackageModel.fromJson(Map<String, dynamic> json) => PackageModel(
        id: json["id"],
        name: json["name"],
        catagoryId: json["catagory_id"] == null
            ? null
            : BookingCatagory.fromMap(json["catagory_id"]),
        photographerId: json["photographer_id"],
        price: json["price"],
        time: json["time"],
        photos: json["photos"],
        description: json["description"],
        coverImage: json["cover_image"],
        locationBooking: json["location_booking"] == null
            ? []
            : List<Location>.from(
                json["location_booking"]!.map((x) => Location.fromMap(x))),
        priceindigit: json["priceindigit"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "photographer_id": photographerId,
        "price": price,
        "time": time,
        "photos": photos,
        "description": description,
        "cover_image": coverImage,
        "priceindigit": priceindigit,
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
    this.priceindigit,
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
  String? priceindigit;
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
        priceindigit: json["priceindigit"].toString(),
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
  CreateBookingItem({
    required this.name,
    required this.catagoryId,
    required this.price,
    required this.time,
    required this.photos,
    required this.description,
    required this.coverImage,
    required this.locations,
  });

  String name;
  int catagoryId;
  String price;
  int time;
  String photos;
  String description;
  String? coverImage;
  List<int> locations;
  Map<String, dynamic> toMap() => {
        "name": name,
        "catagory_id": catagoryId.toString(),
        "price": price.toString(),
        "time": time.toString(),
        "photos": photos,
        "description": description,
        "cover_image": coverImage,
        "location_ids": locations,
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
      );

  String toJson() => json.encode(toMap());
}

class UpdateBookingItem {
  UpdateBookingItem({
    required this.id,
    required this.name,
    required this.catagoryId,
    required this.price,
    required this.time,
    required this.photos,
    required this.description,
    this.coverImage,
  });

  int id;
  String name;
  int catagoryId;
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
      );

  String toJson() => json.encode(toMap());
}
