// To parse this JSON data, do
//
//     final currencyModel = currencyModelFromMap(jsonString);

import 'package:meta/meta.dart';
import 'dart:convert';

class CurrencyModel {
  CurrencyModel({
    required this.id,
    required this.name,
    required this.code,
    required this.symbol,
    required this.created,
    required this.updated,
  });

  int id;
  String name;
  String code;
  String symbol;
  DateTime created;
  DateTime updated;

  CurrencyModel copyWith({
    required int id,
    required String name,
    required String code,
    required String symbol,
    required DateTime created,
    required DateTime updated,
  }) =>
      CurrencyModel(
        id: id,
        name: name,
        code: code,
        symbol: symbol,
        created: created,
        updated: updated,
      );

  factory CurrencyModel.fromJson(String str) =>
      CurrencyModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory CurrencyModel.fromMap(Map<String, dynamic> json) => CurrencyModel(
        id: json["id"],
        name: json["name"],
        code: json["code"],
        symbol: json["symbol"],
        created: DateTime.parse(json["created"]),
        updated: DateTime.parse(json["updated"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "code": code,
        "symbol": symbol,
        "created": created.toIso8601String(),
        "updated": updated.toIso8601String(),
      };
}
