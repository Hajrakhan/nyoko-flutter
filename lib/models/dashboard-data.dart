import 'dart:convert';

import 'package:nyoko/models/user.dart';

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
  UserModel? user;

  DashbaordData({
    this.rating,
    this.packages,
    this.user,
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
        user: json["bookmarked_user"] == null
            ? null
            : UserModel.fromMap(json["profile"]),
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
