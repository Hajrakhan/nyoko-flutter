import 'dart:convert';

class SetAvailibityModel {
  SetAvailibityModel({
    this.startDate,
    this.endDate,
  });

  DateTime? startDate;
  DateTime? endDate;

  factory SetAvailibityModel.fromJson(String str) =>
      SetAvailibityModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory SetAvailibityModel.fromMap(Map<String, dynamic> json) =>
      SetAvailibityModel(
        startDate: json["start_date"] == null
            ? null
            : DateTime.parse(json["start_date"]),
        endDate:
            json["end_date"] == null ? null : DateTime.parse(json["end_date"]),
      );

  Map<String, dynamic> toMap() => {
        "start_date": "${startDate?.toIso8601String()}",
        "end_date": "${endDate?.toIso8601String()}",
      };
}
