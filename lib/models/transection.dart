import 'dart:convert';

import 'package:nyoko/models/topten.dart';
import 'package:nyoko/models/user.dart';

class Transaction {
  int id;
  int user;
  int photographer;
  BookingId bookingId;
  String amount;
  String transactionFee;
  StatusId typeId;
  StatusId statusId;
  DateTime created;
  DateTime updated;

  Transaction({
    required this.id,
    required this.user,
    required this.photographer,
    required this.bookingId,
    required this.amount,
    required this.transactionFee,
    required this.typeId,
    required this.statusId,
    required this.created,
    required this.updated,
  });

  factory Transaction.fromJson(String str) =>
      Transaction.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Transaction.fromMap(Map<String, dynamic> json) => Transaction(
        id: json["id"],
        user: json["user"],
        photographer: json["photographer"],
        bookingId: BookingId.fromMap(json["bookingId"]),
        amount: json["amount"],
        transactionFee: json["transaction_fee"],
        typeId: StatusId.fromMap(json["type_id"]),
        statusId: StatusId.fromMap(json["status_id"]),
        created: DateTime.parse(json["created"]),
        updated: DateTime.parse(json["updated"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "user": user,
        "photographer": photographer,
        "bookingId": bookingId.toMap(),
        "amount": amount,
        "transaction_fee": transactionFee,
        "type_id": typeId.toMap(),
        "status_id": statusId.toMap(),
        "created": created.toIso8601String(),
        "updated": updated.toIso8601String(),
      };
}

class BookingId {
  int id;
  Photographer photographer;
  UserModel user;
  bool paymentStatus;
  DateTime startDate;
  DateTime endDate;
  BookingItemId bookingItemId;
  String about;
  int bookingStatus;
  String price;
  String location;
  dynamic lat;
  dynamic lng;
  StatusId status;

  BookingId({
    required this.id,
    required this.photographer,
    required this.user,
    required this.paymentStatus,
    required this.startDate,
    required this.endDate,
    required this.bookingItemId,
    required this.about,
    required this.bookingStatus,
    required this.price,
    required this.location,
    required this.lat,
    required this.lng,
    required this.status,
  });

  factory BookingId.fromJson(String str) => BookingId.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory BookingId.fromMap(Map<String, dynamic> json) => BookingId(
        id: json["id"],
        photographer: Photographer.fromMap(json["photographer"]),
        user: UserModel.fromMap(json["user"]),
        paymentStatus: json["payment_status"],
        startDate: DateTime.parse(json["start_date"]),
        endDate: DateTime.parse(json["end_date"]),
        bookingItemId: BookingItemId.fromMap(json["bookingItem_id"]),
        about: json["about"],
        bookingStatus: json["bookingStatus"],
        price: json["price"],
        location: json["location"] == null ? '' : json["location"],
        lat: json["lat"],
        lng: json["lng"],
        status: StatusId.fromMap(json["status"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "photographer": photographer,
        "user": user,
        "payment_status": paymentStatus,
        "start_date": startDate.toIso8601String(),
        "end_date": endDate.toIso8601String(),
        "bookingItem_id": bookingItemId.toMap(),
        "about": about,
        "bookingStatus": bookingStatus,
        "price": price,
        "location": location,
        "lat": lat,
        "lng": lng,
        "status": status.toMap(),
      };
}

class BookingItemId {
  int id;
  String name;
  int catagoryId;
  int photographerId;
  String price;
  int time;
  String photos;
  String description;
  String coverImage;
  double? priceindigit;

  BookingItemId({
    required this.id,
    required this.name,
    required this.catagoryId,
    required this.photographerId,
    required this.price,
    required this.time,
    required this.photos,
    required this.description,
    required this.coverImage,
    required this.priceindigit,
  });

  factory BookingItemId.fromJson(String str) =>
      BookingItemId.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory BookingItemId.fromMap(Map<String, dynamic> json) => BookingItemId(
        id: json["id"],
        name: json["name"],
        catagoryId: json["catagory_id"],
        photographerId: json["photographer_id"],
        price: json["price"],
        time: json["time"],
        photos: json["photos"],
        description: json["description"],
        coverImage: json["cover_image"],
        priceindigit: json["priceindigit"],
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
        "priceindigit": priceindigit,
      };
}

class StatusId {
  int id;
  String name;
  String description;
  bool? enabled;

  StatusId({
    required this.id,
    required this.name,
    required this.description,
    this.enabled,
  });

  factory StatusId.fromJson(String str) => StatusId.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory StatusId.fromMap(Map<String, dynamic> json) => StatusId(
        id: json["id"],
        name: json["name"],
        description: json["description"],
        enabled: json["enabled"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "description": description,
        "enabled": enabled,
      };
}
