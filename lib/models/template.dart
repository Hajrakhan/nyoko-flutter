// To parse this JSON data, do
//
//     final template = templateFromJson(jsonString);

import 'dart:convert';

List<Template> templateFromJson(String str) =>
    List<Template>.from(json.decode(str).map((x) => Template.fromJson(x)));

String templateToJson(List<Template> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Template {
  int? id;
  String? title;
  String? description;

  Template({
    this.id,
    this.title,
    this.description,
  });

  factory Template.fromJson(Map<String, dynamic> json) => Template(
        id: json["id"],
        title: json["title"],
        description: json["description"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "description": description,
      };
}
