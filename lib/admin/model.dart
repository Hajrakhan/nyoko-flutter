import 'dart:convert';

import 'package:nyoko/models/user.dart';

AprovalRequests aprovalRequestFromJson(String str) =>
    AprovalRequests.fromJson(json.decode(str));

class AprovalRequests {
  int? count;
  List<Data>? results;

  AprovalRequests({this.count, this.results});

  factory AprovalRequests.fromJson(Map<String, dynamic> json) {
    print(json);
    return AprovalRequests(
      count: json['count'],
      results: List<Data>.from(json["results"]!.map((x) => Data.fromJson(x))),
    );
  }
}

class Data {
  int? id;
  UserModel? user;
  int? userSettings;
  List<int>? portfolioImages;
  List<int>? bookingItems;
  bool? approved;
  DateTime? dateCreated;
  DateTime? dateUpdated;

  Data({
    required this.id,
    required this.user,
    required this.userSettings,
    required this.portfolioImages,
    required this.bookingItems,
    required this.approved,
    required this.dateCreated,
    required this.dateUpdated,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: json['id'],
      user: UserModel.fromMap(json['user']),
      userSettings: json['user_settings'],
      portfolioImages: List<int>.from(json['portfolio_images']),
      bookingItems: List<int>.from(json['booking_items']),
      approved: json['approved'],
      dateCreated: DateTime.parse(json['date_created']),
      dateUpdated: DateTime.parse(json['date_updated']),
    );
  }
}
