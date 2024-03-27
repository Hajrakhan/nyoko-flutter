import 'dart:convert';

TopTenModel topTenModelFromJson(String str) =>
    TopTenModel.fromJson(json.decode(str));

String topTenModelToJson(TopTenModel data) => json.encode(data.toJson());

class TopTenModel {
  int? rank;
  int? amount;
  String? currency;
  String? symbol;
  List<Datum>? data;
  TopTenModel({
    this.rank,
    this.amount,
    this.currency,
    this.symbol,
    this.data,
  });

  factory TopTenModel.fromJson(Map<String, dynamic> json) => TopTenModel(
        rank: json["rank"],
        amount: json["amount"],
        currency: json["currency"],
        symbol: json["symbol"],
        data: json["data"] == null
            ? []
            : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "rank": rank,
        "amount": amount,
        "currency": currency,
        "symbol": symbol,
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
  int? photographerCurrency;
  int? revenue;

  Datum({
    this.photographer,
    this.photographerId,
    this.photographerUsername,
    this.photographerFirstName,
    this.photographerLastName,
    this.photographerPhone,
    this.photographerEmail,
    this.photographerCurrency,
    this.revenue,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        photographer: json["photographer"],
        photographerId: json["photographerId"],
        photographerUsername: json["photographerUsername"],
        photographerFirstName: json["photographerFirstName"] ?? "",
        photographerLastName: json["photographerLastName"] ?? "",
        photographerPhone: json["photographerPhone"],
        photographerEmail: json["photographerEmail"],
        photographerCurrency: json["photographerCurrency"],
        revenue: json["revenue"],
      );

  Map<String, dynamic> toJson() => {
        "photographer": photographer,
        "photographerId": photographerId,
        "photographerUsername": photographerUsername,
        "photographerFirstName": photographerFirstName,
        "photographerLastName": photographerLastName,
        "photographerPhone": photographerPhone,
        "photographerEmail": photographerEmail,
        "photographerCurrency": photographerCurrency,
        "revenue": revenue,
      };
}
