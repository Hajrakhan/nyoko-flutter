// To parse this JSON data, do
//
//     final DropboxFileModel = DropboxFileModelFromMap(jsonString);

import 'dart:convert';

import 'package:nyoko/models/transection.dart';
import 'package:nyoko/models/user.dart';

class DropboxFileModel {
  DropboxFileModel({
    this.id,
    this.bookingDiliverable,
    this.file,
    this.name,
    this.size,
    this.dateCreated,
  });

  int? id;
  BookingDiliverable? bookingDiliverable;
  String? file;
  String? name;
  int? size;
  String? dateCreated;

  factory DropboxFileModel.fromJson(String str) =>
      DropboxFileModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory DropboxFileModel.fromMap(Map<String, dynamic> json) =>
      DropboxFileModel(
        id: json["id"],
        bookingDiliverable: json["booking_diliverable"] == null
            ? null
            : BookingDiliverable.fromMap(json["booking_diliverable"]),
        file: json["file"].replaceFirst(
            "https://www.dropbox.com", "https://dl.dropboxusercontent.com"),
        name: json["name"],
        size: json["size"],
        dateCreated: json["date_created"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "booking_diliverable": bookingDiliverable?.toMap(),
        "file": file,
        "name": name,
        "size": size,
        "date_created": dateCreated,
      };
}

class BookingDiliverable {
  BookingDiliverable({
    this.id,
    this.booking,
    this.folder,
    this.downloadLink,
    this.totalFiles,
    this.downloadable,
  });

  int? id;
  Booking? booking;
  String? folder;
  dynamic downloadLink;
  int? totalFiles;
  bool? downloadable;

  factory BookingDiliverable.fromJson(String str) =>
      BookingDiliverable.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory BookingDiliverable.fromMap(Map<String, dynamic> json) =>
      BookingDiliverable(
        id: json["id"],
        booking:
            json["booking"] == null ? null : Booking.fromMap(json["booking"]),
        folder: json["folder"],
        downloadLink: json["download_link"],
        totalFiles: json["totalFiles"],
        downloadable: json["downloadable"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "booking": booking?.toMap(),
        "folder": folder,
        "download_link": downloadLink,
        "totalFiles": totalFiles,
        "downloadable": downloadable,
      };
}

class Booking {
  Booking({
    this.id,
    this.photographer,
    this.user,
    this.paymentStatus,
    this.startDate,
    this.endDate,
    this.bookingItemId,
    this.about,
    this.bookingStatus,
  });

  int? id;
  Photographer? photographer;
  UserModel? user;
  bool? paymentStatus;
  DateTime? startDate;
  DateTime? endDate;
  BookingItemId? bookingItemId;
  String? about;
  int? bookingStatus;

  factory Booking.fromJson(String str) => Booking.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Booking.fromMap(Map<String, dynamic> json) => Booking(
        id: json["id"],
        photographer: Photographer.fromJson(json["photographer"]),
        user: UserModel.fromMap(json["user"]),
        paymentStatus: json["payment_status"],
        startDate: json["start_date"] == null
            ? null
            : DateTime.parse(json["start_date"]),
        endDate:
            json["end_date"] == null ? null : DateTime.parse(json["end_date"]),
        bookingItemId: json["bookingItem_id"] == null
            ? null
            : BookingItemId.fromMap(json["bookingItem_id"]),
        about: json["about"],
        bookingStatus: json["bookingStatus"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "photographer": photographer,
        "user": user,
        "payment_status": paymentStatus,
        "start_date": startDate?.toIso8601String(),
        "end_date": endDate?.toIso8601String(),
        "bookingItem_id": bookingItemId?.toMap(),
        "about": about,
        "bookingStatus": bookingStatus,
      };
}

class BookingItemId {
  BookingItemId({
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
