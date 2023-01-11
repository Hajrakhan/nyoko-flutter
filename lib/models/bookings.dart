import 'dart:convert';

import 'package:nyoko/models/user.dart';

class BookingModel {
  BookingModel({
    this.id,
    this.photographer,
    this.user,
    this.paymentStatus,
    required this.startDate,
    required this.endDate,
    required this.bookingItemId,
    required this.about,
    this.bookingStatus,
  });

  int? id;
  UserModel? photographer;
  UserModel? user;
  bool? paymentStatus;
  final DateTime startDate;
  final DateTime endDate;
  final int bookingItemId;
  final String about;
  BookingStatus? bookingStatus;

  factory BookingModel.fromJson(String str) =>
      BookingModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory BookingModel.fromMap(Map<String, dynamic> json) => BookingModel(
        id: json["id"],
        photographer: json["photographer"],
        user: json["user"],
        paymentStatus: json["payment_status"],
        startDate: DateTime.parse(json["start_date"]),
        endDate: DateTime.parse(json["end_date"]),
        bookingItemId: json["bookingItem_id"],
        about: json["about"],
        bookingStatus: json["bookingStatus"],
      );

  Map<String, dynamic> toMap() => {
        "start_date": startDate.toIso8601String(),
        "end_date": endDate.toIso8601String(),
        "bookingItem_id": bookingItemId,
        "about": about,
      };
}

class BookingStatus {
  BookingStatus({
    required this.id,
    required this.name,
    this.description,
  });

  final int id;
  final String name;
  String? description;

  factory BookingStatus.fromJson(String str) =>
      BookingStatus.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory BookingStatus.fromMap(Map<String, dynamic> json) => BookingStatus(
        id: json["id"],
        name: json["name"],
        description: json["description"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "description": description,
      };
}

class BookingCatagory {
  int id;
  String name;
  String description;

  BookingCatagory(
      {required this.name, required this.description, required this.id});

  factory BookingCatagory.fromJson(String str) =>
      BookingCatagory.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory BookingCatagory.fromMap(Map<String, dynamic> json) => BookingCatagory(
        id: json["id"],
        name: json["name"],
        description: json["description"] ?? "",
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "description": description,
      };
}
