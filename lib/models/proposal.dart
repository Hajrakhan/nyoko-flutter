import 'dart:convert';

import 'package:nyoko/models/packages.dart';

class ProposalModel {
  ProposalModel({
    this.photographerReviews,
    this.proposal,
  });

  PhotographerReviews? photographerReviews;
  ProposalBookingModel? proposal;

  factory ProposalModel.fromJson(String str) =>
      ProposalModel.fromMap(json.decode(str));

  factory ProposalModel.fromMap(Map<String, dynamic> json) => ProposalModel(
        photographerReviews:
            PhotographerReviews.fromMap(json["photographer_reviews"]),
        proposal: ProposalBookingModel.fromMap(json["proposal"]),
      );
}

class PhotographerReviews {
  int avgRating;
  int totalReviews;

  PhotographerReviews({required this.avgRating, required this.totalReviews});

  factory PhotographerReviews.fromJson(String str) =>
      PhotographerReviews.fromMap(json.decode(str));

  factory PhotographerReviews.fromMap(Map<String, dynamic> json) =>
      PhotographerReviews(
        avgRating: json["avg_rating"],
        totalReviews: json["total_reviews"],
      );
}

class ProposalBookingModel {
  ProposalBookingModel({
    this.id,
    this.bookingItemId,
    this.about,
    this.price,
    this.created,
    this.lat,
    this.lng,
    this.updated,
    this.location,
    this.customer_email,
    this.end_date,
    this.status,
    this.secret_key,
    this.start_date,
  });

  String? created;
  String? customer_email;
  DateTime? end_date;
  int? id;
  String? lat;
  String? lng;
  String? location;
  String? price;
  String? secret_key;
  DateTime? start_date;
  String? status;
  String? updated;
  String? about;
  BookingItem? bookingItemId;

  factory ProposalBookingModel.fromMap(Map<String, dynamic> json) =>
      ProposalBookingModel(
        id: json["id"],
        location: json["location"],
        customer_email: json["customer_email"],
        status: json["status"],
        secret_key: json["secret_key"],
        start_date: json["start_date"] != null
            ? DateTime.parse(json["start_date"])
            : null,
        end_date:
            json["end_date"] != null ? DateTime.parse(json["end_date"]) : null,
        bookingItemId: BookingItem.fromMap(json["booking_item"] ?? {}),
        about: json["about"],
        price: json["price"],
        lat: json["lat"] ?? "",
        lng: json["lng"] ?? "",
      );
}
