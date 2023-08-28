import 'dart:convert';

class ChecklistModel {
  ChecklistModel({
    required this.bookingItem,
    required this.portfolio,
    required this.profileCompleted,
    required this.profileCompletionPercentage,
  });

  bool bookingItem;
  bool portfolio;
  bool profileCompleted;
  int profileCompletionPercentage;

  ChecklistModel copyWith({
    required bool bookingItem,
    required bool portfolio,
    required bool profileCompleted,
    required int profileCompletionPercentage,
  }) =>
      ChecklistModel(
        bookingItem: bookingItem,
        portfolio: portfolio,
        profileCompleted: profileCompleted,
        profileCompletionPercentage: profileCompletionPercentage,
      );

  factory ChecklistModel.fromJson(String str) =>
      ChecklistModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ChecklistModel.fromMap(Map<String, dynamic> json) => ChecklistModel(
        bookingItem: json["booking_item_exists"],
        portfolio: json["portfolio_exists"],
        profileCompleted: json["profile_completed"],
        profileCompletionPercentage: json["profile_completion_percentage"],
      );

  Map<String, dynamic> toMap() => {
        "booking_item_exists": bookingItem,
        "portfolio_exists": portfolio,
        "profile_completed": profileCompleted,
        "profile_completion_percentage": profileCompletionPercentage,
      };
}
