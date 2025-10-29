import 'dart:convert';
import 'dart:math';

class PortfolioImage {
  PortfolioImage(
      {this.id,
      this.user,
      this.type,
      this.file,
      this.thumbnail,
      this.details,
      this.featured,
      this.tags,
      this.metaData});

  int? id;
  int? user;
  String? type;
  String? file;
  dynamic thumbnail;
  String? details;
  bool? featured;
  String? tags;
  final Map<String, dynamic>? metaData;

  factory PortfolioImage.fromJson(String str) =>
      PortfolioImage.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory PortfolioImage.fromMap(Map<String, dynamic> json) => PortfolioImage(
        id: json["id"] is int? ? json["id"] : Random().nextInt(1000000) ?? 0,
        user: json["user"],
        type: json["type"],
        file: json["file"],
        thumbnail: json["thumbnail"],
        details: json["details"],
        featured: json["featured"],
        tags: json["tags"] is String? ? json["tags"] : "",
        metaData: json["metadata"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "user": user,
        "type": type,
        "file": file,
        "thumbnail": thumbnail,
        "details": details,
        "featured": featured,
        "tags": tags,
      };
}
