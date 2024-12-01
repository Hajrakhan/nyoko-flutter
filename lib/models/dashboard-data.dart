// To parse this JSON data, do
//
//     final dashbaordData = dashbaordDataFromJson(jsonString);

import 'dart:convert';

DashbaordData dashbaordDataFromJson(String str) =>
    DashbaordData.fromJson(json.decode(str));

String dashbaordDataToJson(DashbaordData data) => json.encode(data.toJson());

class DashbaordData {
  double? rating;
  int? packages;
  int? completedBookings;
  int? totalEarning;
  int? profileCompletion;
  int? ranking;
  String? currency;

  DashbaordData({
    this.rating,
    this.packages,
    this.completedBookings,
    this.totalEarning,
    this.profileCompletion,
    this.ranking,
    this.currency,
  });

  factory DashbaordData.fromJson(Map<String, dynamic> json) => DashbaordData(
        rating: json["rating"] == null ? 0.0 : json["rating"]?.toDouble(),
        packages: json["packages"],
        completedBookings: json["completed_bookings"],
        totalEarning: json["total_earning"],
        profileCompletion: json["profile_completion"],
        ranking: json["ranking"],
        currency: json["currency"],
      );

  Map<String, dynamic> toJson() => {
        "rating": rating,
        "packages": packages,
        "completed_bookings": completedBookings,
        "total_earning": totalEarning,
        "profile_completion": profileCompletion,
        "ranking": ranking,
        "currency": currency,
      };
}
