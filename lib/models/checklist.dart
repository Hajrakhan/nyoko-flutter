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
        profilePicture: json["profile_picture"],
        bookingItem: json["booking_item"],
        portfolio: json["portfolio"],
        coverPhoto: json["cover_photo"],
        profileCompleted: json["profile_completed"],
        profileCompletionPercentage: json["profile_completion_percentage"],
      );

  Map<String, dynamic> toMap() => {
        "profile_picture": profilePicture,
        "booking_item": bookingItem,
        "portfolio": portfolio,
        "cover_photo": coverPhoto,
        "profile_completed": profileCompleted,
        "profile_completion_percentage": profileCompletionPercentage,
      };
}
