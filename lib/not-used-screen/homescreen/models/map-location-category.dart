import 'package:nyoko/models/file.dart';
import 'package:nyoko/models/portfolio-images.dart';
import 'package:nyoko/models/review.dart';

class MapLocationCategoryResponse {
  List<MapLocationCategory>? categories;

  List<Review>? reviews;

  MapLocationCategoryResponse({this.categories, this.reviews});

  factory MapLocationCategoryResponse.fromJson(Map<String, dynamic> json) =>
      MapLocationCategoryResponse(
        categories: (json['categories'] as List<dynamic>?)
                ?.map((item) => MapLocationCategory.fromJson(item))
                .toList() ??
            [],
        reviews: (json['reviews'] as List<dynamic>?)
                ?.map((item) => Review.fromJson(item))
                .toList() ??
            [],
      );
}

class MapLocationCategory {
  String? id;
  String? icon;
  String? name;
  String? color;
  bool? isActive;

  MapLocationCategory({
    this.id,
    this.icon,
    this.name,
    this.color,
    this.isActive = false,
  });

  factory MapLocationCategory.fromJson(Map<String, dynamic> json) =>
      MapLocationCategory(
        id: json['id'].toString(),
        icon: json['icon'],
        name: json['name'] ?? "",
        color: json['color'],
        isActive: json['is_active'] as bool,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
      };
}
