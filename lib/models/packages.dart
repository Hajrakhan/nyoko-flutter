// To parse this JSON data, do
//
//     final packageModel = packageModelFromMap(jsonString);

import 'dart:convert';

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
