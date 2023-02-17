// ignore: file_names

import 'dart:convert';

class DeliverableModel {
  DeliverableModel({
    required this.id,
    required this.booking,
    this.folder,
    this.downloadLink,
    required this.totalFiles,
    required this.downloadable,
  });

  int id;
  Booking booking;
  String? folder;
  String? downloadLink;
  int? totalFiles;
  bool? downloadable;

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
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "booking": booking.toMap(),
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
    required this.paymentStatus,
    required this.startDate,
    required this.endDate,
    required this.bookingItemId,
    required this.about,
    required this.bookingStatus,
  });

  int id;
  int photographer;
  int user;
  bool paymentStatus;
  DateTime startDate;
  DateTime endDate;
  int bookingItemId;
  String about;
  int bookingStatus;

  Booking copyWith({
    required int id,
    required int photographer,
    required int user,
    bool? paymentStatus,
    DateTime? startDate,
    DateTime? endDate,
    int? bookingItemId,
    String? about,
    int? bookingStatus,
  }) =>
      Booking(
        id: id,
        photographer: photographer,
        user: user,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        bookingItemId: bookingItemId ?? this.bookingItemId,
        about: about ?? this.about,
        bookingStatus: bookingStatus ?? this.bookingStatus,
      );

  factory Booking.fromJson(String str) => Booking.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Booking.fromMap(Map<String, dynamic> json) => Booking(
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
        "id": id,
        "photographer": photographer,
        "user": user,
        "payment_status": paymentStatus,
        "start_date": startDate.toIso8601String(),
        "end_date": endDate.toIso8601String(),
        "bookingItem_id": bookingItemId,
        "about": about,
        "bookingStatus": bookingStatus,
      };
}
