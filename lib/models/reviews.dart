// To parse this JSON data, do
//
//     final reviewsModel = reviewsModelFromMap(jsonString);

import 'dart:convert';

class ReviewsModel {
  ReviewsModel({
    this.id,
    required this.bookingId,
    this.userId,
    this.photographerId,
    required this.rating,
    required this.review,
    this.created,
    this.updated,
  });

  int? id;
  final int bookingId;
  int? userId;
  int? photographerId;
  final int rating;
  final String review;
  DateTime? created;
  DateTime? updated;

  factory ReviewsModel.fromJson(String str) =>
      ReviewsModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ReviewsModel.fromMap(Map<String, dynamic> json) => ReviewsModel(
        id: json["id"],
        bookingId: json["booking_id"],
        userId: json["user_id"],
        photographerId: json["photographer_id"],
        rating: json["rating"],
        review: json["review"],
        created: DateTime.parse(json["created"]),
        updated: DateTime.parse(json["updated"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "booking_id": bookingId,
        "user_id": userId,
        "photographer_id": photographerId,
        "rating": rating,
        "review": review,
        "created": created?.toIso8601String(),
        "updated": updated?.toIso8601String(),
      };
}
