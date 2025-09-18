// ignore: file_names

import 'dart:convert';

import 'package:nyoko/not-used-screen/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/transection.dart';
import 'package:nyoko/models/user.dart';

DeliverableModel deliverableDataFromJson(String str) =>
    DeliverableModel.fromJson(json.decode(str));

String deliverableDataToJson(DeliverableModel data) =>
    json.encode(data.toJson());

class DeliverableModel {
  DeliverableModel(
      {this.id,
      this.booking,
      this.folder,
      this.downloadLink,
      this.totalFiles,
      this.downloadable,
      this.externalLink});

  int? id;
  Booking? booking;
  String? folder;
  String? downloadLink;
  int? totalFiles;
  bool? downloadable;
  String? externalLink;
  DeliverableModel copyWith({
    required int id,
    required Booking booking,
    String? folder,
    String? downloadLink,
    int? totalFiles,
    bool? downloadable,
  }) =>
      DeliverableModel(
        id: id,
        booking: booking,
        folder: folder ?? this.folder,
        downloadLink: downloadLink ?? this.downloadLink,
        totalFiles: totalFiles ?? this.totalFiles,
        downloadable: downloadable ?? this.downloadable,
      );

  factory DeliverableModel.fromJson(String str) =>
      DeliverableModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory DeliverableModel.fromMap(Map<String, dynamic> json) =>
      DeliverableModel(
          id: json["id"],
          booking: Booking.fromMap(json["booking"]),
          folder: json["folder"] ?? "",
          downloadLink: json["download_link"] ?? "",
          totalFiles: json["totalFiles"] ?? 0,
          downloadable: json["downloadable"] ?? false,
          externalLink: json["external_link"]);

  Map<String, dynamic> toMap() => {
        "id": id,
        "booking": booking!.toMap(),
        "folder": folder,
        "download_link": downloadLink,
        "totalFiles": totalFiles,
        "downloadable": downloadable,
      };
}

class Booking {
  Booking({
    required this.id,
    required this.photographer,
    required this.user,
    required this.startDate,
    required this.endDate,
    this.bookingItemId,
    required this.about,
    required this.bookingStatus,
  });

  int id;
  Photographer photographer;
  UserModel user;
  DateTime startDate;
  DateTime endDate;
  BookingItemBookingModel? bookingItemId;
  String about;
  int bookingStatus;

  factory Booking.fromJson(String str) => Booking.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Booking.fromMap(Map<String, dynamic> json) => Booking(
        id: json["id"],
        photographer: Photographer.fromJson(json["photographer"]),
        user: UserModel.fromMap(json["user"]),
        startDate: DateTime.parse(json["start_date"]),
        endDate: DateTime.parse(json["end_date"]),
        bookingItemId: BookingItemBookingModel.fromMap(json["bookingItem_id"]),
        about: json["about"],
        bookingStatus: json["bookingStatus"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "photographer": photographer,
        "user": user,
        "start_date": startDate.toIso8601String(),
        "end_date": endDate.toIso8601String(),
        "bookingItem_id": bookingItemId,
        "about": about,
        "bookingStatus": bookingStatus,
      };
}
