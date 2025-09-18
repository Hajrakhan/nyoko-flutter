import 'package:nyoko/models/file.dart';
import 'package:nyoko/models/portfolio-images.dart';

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
