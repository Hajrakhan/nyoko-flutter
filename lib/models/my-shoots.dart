import 'dart:convert';

import 'package:nyoko/not-used-screen/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/deliverable.dart';

class MyShootsModel {
  MyShootsModel({
    this.count,
    this.next,
    this.previous,
    this.results,
  });

  int? count;
  String? next;
  String? previous;
  List<MyShoots>? results;

  factory MyShootsModel.fromJson(String str) =>
      MyShootsModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory MyShootsModel.fromMap(Map<String, dynamic> json) => MyShootsModel(
        count: json["count"] ?? 0,
        next: json["next"],
        previous: json["previous"],
        results: json["results"] == null
            ? []
            : List<MyShoots>.from(
                json["results"].map((x) => MyShoots.fromMap(x))),
      );

  Map<String, dynamic> toMap() => {
        "count": count,
        "next": next,
        "previous": previous,
        "results": results == null
            ? []
            : List<dynamic>.from(results!.map((x) => x.toMap())),
      };
}

class MyShoots {
  MyShoots({
    required this.id,
    this.booking,
    this.bookingDate,
    this.bookingStatus,
    this.bookingTitle,
    this.clientName,
    this.copied,
    this.dateCreated,
    this.downloadLink,
    this.downloadUrl,
    this.downloadable,
    this.externalLink,
    this.folder,
    this.photographerName,
    this.totalFiles,
    this.totalSizeMb,
    this.deliverable,
    this.uploadToken,
  });

  int id;
  BookingModel? booking;
  DateTime? bookingDate;
  String? bookingStatus;
  String? bookingTitle;
  String? clientName;
  bool? copied;
  DateTime? dateCreated;
  String? downloadLink;
  String? downloadUrl;
  bool? downloadable;
  String? externalLink;
  String? folder;
  String? photographerName;
  int? totalFiles;
  int? totalSizeMb;
  String? uploadToken;
  DeliverableModel? deliverable;

  factory MyShoots.fromJson(String str) => MyShoots.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory MyShoots.fromMap(Map<String, dynamic> json) => MyShoots(
        id: json["id"] ?? 0,
        booking: json["booking"] == null
            ? null
            : BookingModel.fromMap(json["booking"]),
        deliverable: json["deliverable"] == null
            ? null
            : DeliverableModel.fromMap(json["deliverable"]),
        bookingDate: json["booking_date"] != null
            ? DateTime.parse(json["booking_date"])
            : null,
        bookingStatus: json["booking_status"] ?? "",
        bookingTitle: json["booking_title"] ?? "",
        clientName: json["client_name"] ?? "",
        copied: json["copied"] ?? false,
        dateCreated: json["date_created"] != null
            ? DateTime.parse(json["date_created"])
            : null,
        downloadLink: json["download_link"] ?? "",
        downloadUrl: json["download_url"] ?? "",
        downloadable: json["downloadable"] ?? false,
        externalLink: json["external_link"] ?? "",
        folder: json["folder"] ?? "",
        photographerName: json["photographer_name"] ?? "",
        totalFiles: json["totalFiles"] == null ? null : json["totalFiles"],
        totalSizeMb:
            json["total_size_mb"] == null ? null : json["total_size_mb"],
        uploadToken: json["upload_token"] == null ? null : json["upload_token"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "booking": booking!.toMap(),
        "booking_date": bookingDate,
        "booking_status": bookingStatus,
        "booking_title": bookingTitle,
        "client_name": clientName,
        "copied": copied,
        "date_created": dateCreated,
        "download_link": downloadLink,
        "download_url": downloadUrl,
        "downloadable": downloadable,
        "external_link": externalLink,
        "folder": folder,
        "photographer_name": photographerName,
        "totalFiles": totalFiles,
        "total_size_mb": totalSizeMb,
        "upload_token": uploadToken,
      };
}
