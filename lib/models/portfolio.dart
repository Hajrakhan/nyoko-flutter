import 'dart:convert';

class PortfolioModel {
  PortfolioModel({
    required this.id,
    required this.user,
    this.type,
    required this.file,
    this.details,
    this.featured,
    this.tags,
  });

  int id;
  int user;
  String? type;
  String file;
  String? details;
  bool? featured;
  String? tags;

  factory PortfolioModel.fromJson(String str) =>
      PortfolioModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory PortfolioModel.fromMap(Map<String, dynamic> json) => PortfolioModel(
        id: json["id"],
        user: json["user"],
        type: json["type"] ?? '',
        file: json["file"],
        details: json["details"] ?? '',
        featured: json["featured"] ?? false,
        tags: json["tags"] ?? '',
      );

  Map<String, dynamic> toMap() => {
        "id": id == null ? null : id,
        "user": user == null ? null : user,
        "type": type == null ? null : type,
        "file": file == null ? null : file,
        "details": details == null ? null : details,
        "featured": featured == null ? null : featured,
        "tags": tags == null ? null : tags,
      };
}
