import 'dart:convert';

class PortfolioImage {
  PortfolioImage({
    this.id,
    this.user,
    this.type,
    this.file,
    this.thumbnail,
    this.details,
    this.featured,
    this.tags,
  });

  int? id;
  int? user;
  String? type;
  String? file;
  dynamic thumbnail;
  String? details;
  bool? featured;
  String? tags;

  factory PortfolioImage.fromJson(String str) =>
      PortfolioImage.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory PortfolioImage.fromMap(Map<String, dynamic> json) => PortfolioImage(
        id: json["id"],
        user: json["user"],
        type: json["type"],
        file: json["file"],
        thumbnail: json["thumbnail"],
        details: json["details"],
        featured: json["featured"],
        tags: json["tags"],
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
