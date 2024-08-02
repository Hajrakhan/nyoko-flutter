import 'dart:convert';

TopTenModel topTenModelFromJson(String str) =>
    TopTenModel.fromJson(json.decode(str));

String topTenModelToJson(TopTenModel data) => json.encode(data.toJson());

class TopTenModel {
  int? rank;
  int? completedBookings;
  List<Datum>? data;
  TopTenModel({
    this.rank,
    this.completedBookings,
    this.data,
  });

  factory TopTenModel.fromJson(Map<String, dynamic> json) => TopTenModel(
        rank: json["rank"],
        completedBookings: json["completed_bookings"],
        data: json["data"] == null
            ? []
            : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "rank": rank,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Datum {
  int? photographer;
  int? photographerId;
  String? photographerUsername;
  String? photographerFirstName;
  String? photographerLastName;
  String? photographerPhone;
  String? photographerEmail;
  int? completedBookings;
  int? rank;

  Datum(
      {this.photographer,
      this.photographerId,
      this.photographerUsername,
      this.photographerFirstName,
      this.photographerLastName,
      this.rank,
      this.photographerPhone,
      this.photographerEmail,
      this.completedBookings});

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
      photographer: json["photographer"],
      photographerId: json["photographerId"],
      photographerUsername: json["photographerUsername"],
      photographerFirstName: json["photographerFirstName"] ?? "",
      photographerLastName: json["photographerLastName"] ?? "",
      photographerPhone: json["photographerPhone"],
      photographerEmail: json["photographerEmail"],
      completedBookings: json["completed_bookings"],
      rank: json["rank"]);

  Map<String, dynamic> toJson() => {
        "photographer": photographer,
        "photographerId": photographerId,
        "photographerUsername": photographerUsername,
        "photographerFirstName": photographerFirstName,
        "photographerLastName": photographerLastName,
        "photographerPhone": photographerPhone,
        "photographerEmail": photographerEmail,
      };
}
