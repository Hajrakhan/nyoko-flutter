import 'dart:convert';

class ChecklistModel {
  ChecklistModel({
    required this.profilePicture,
    required this.bookingItem,
    required this.portfolio,
    required this.coverPhoto,
    required this.profileCompleted,
    required this.profileCompletionPercentage,
  });

  bool profilePicture;
  bool bookingItem;
  bool portfolio;
  bool coverPhoto;
  bool profileCompleted;
  int profileCompletionPercentage;

  ChecklistModel copyWith({
    required bool profilePicture,
    required bool bookingItem,
    required bool portfolio,
    required bool coverPhoto,
    required bool profileCompleted,
    required int profileCompletionPercentage,
  }) =>
      ChecklistModel(
        profilePicture: profilePicture,
        bookingItem: bookingItem,
        portfolio: portfolio,
        coverPhoto: coverPhoto,
        profileCompleted: profileCompleted,
        profileCompletionPercentage: profileCompletionPercentage,
      );

  factory ChecklistModel.fromJson(String str) =>
      ChecklistModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ChecklistModel.fromMap(Map<String, dynamic> json) => ChecklistModel(
        profilePicture: json["profile_pic_exists"],
        bookingItem: json["booking_item_exists"],
        portfolio: json["portfolio_exists"],
        coverPhoto: json["cover_photo_exists"],
        profileCompleted: json["profile_completed"],
        profileCompletionPercentage: json["profile_completion_percentage"],
      );

  Map<String, dynamic> toMap() => {
        "profile_pic_exists": profilePicture,
        "booking_item_exists": bookingItem,
        "portfolio_exists": portfolio,
        "cover_photo_exists": coverPhoto,
        "profile_completed": profileCompleted,
        "profile_completion_percentage": profileCompletionPercentage,
      };
}
