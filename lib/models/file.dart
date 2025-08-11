// import 'dart:convert';

// class FileModel {
//   FileModel({
//     this.id,
//     this.user,
//     this.type,
//     this.file,
//     this.details,
//     this.featured,
//     this.tags,
//     this.metaData,
//   });

//   final int? id;
//   final int? user;
//   final String? type;
//   final String? file;
//   final String? details;
//   final bool? featured;
//   final String? tags;
//   final Map<String, dynamic>? metaData;

//   factory FileModel.fromJson(String str) => FileModel.fromMap(json.decode(str));

//   String toJson() => json.encode(toMap());

//   factory FileModel.fromMap(Map<String, dynamic> json) => FileModel(
//         id: json["id"],
//         user: json["user"],
//         type: json["type"] ?? "",
//         file: json["file"] ?? "",
//         details: json["details"] ?? "",
//         featured: json["featured"] ?? false,
//         tags: json["tags"] ?? "",
//         metaData: json["metadata"],
//       );

//   Map<String, dynamic> toMap() => {
//         "id": id,
//         "user": user,
//         "type": type,
//         "file": file,
//         "details": details,
//         "featured": featured,
//         "tags": tags,
//         "metaData": metaData,
//       };
// }
