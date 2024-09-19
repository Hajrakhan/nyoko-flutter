import 'dart:convert';

class PortfolioModel {
  PortfolioModel({
    required this.id,
    required this.user,
    this.type,
    required this.file,
    this.thumbnail,
    this.details,
    this.featured,
    this.isSelected,
    this.tags,
  });

  int id;
  int user;
  String? type;
  String file;
  String? thumbnail;
  String? details;
  bool? featured;
  String? tags;
  bool? isSelected;

  factory PortfolioModel.fromJson(String str) =>
      PortfolioModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory PortfolioModel.fromMap(Map<String, dynamic> json) => PortfolioModel(
      id: json["id"],
      user: json["user"],
      type: json["type"] ?? '',
      file: json["file"],
      thumbnail: json["thumbnail"] ?? '',
      details: json["details"] ?? '',
      featured: json["featured"] ?? false,
      tags: json["tags"] ?? '',
      isSelected: false);

  Map<String, dynamic> toMap() => {
        "id": id,
        "user": user,
        "type": type,
        "file": file,
        "details": details,
        "featured": featured,
        "tags": tags,
      };
}
