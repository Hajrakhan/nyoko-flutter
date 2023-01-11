// To parse this JSON data, do
//
//     final locationsModel = locationsModelFromMap(jsonString);

import 'dart:convert';

class LocationsModel {
  LocationsModel({
    this.id,
    this.name,
    this.googlePlaceId,
    this.googleId,
    this.locality,
    this.areaLevel1,
    this.areaLevel2,
    this.areaLevel3,
    this.country,
    this.postalCode,
    this.lat,
    this.lng,
    this.address,
    this.featured,
  });

  int? id;
  String? name;
  String? googlePlaceId;
  String? googleId;
  String? locality;
  String? areaLevel1;
  String? areaLevel2;
  String? areaLevel3;
  String? country;
  String? postalCode;
  String? lat;
  String? lng;
  String? address;
  bool? featured;

  factory LocationsModel.fromJson(String str) =>
      LocationsModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory LocationsModel.fromMap(Map<String, dynamic> json) => LocationsModel(
        id: json["id"],
        name: json["name"] ?? '',
        googlePlaceId: json["google_place_id"] ?? '',
        googleId: json["google_id"] ?? '',
        locality: json["locality"] ?? '',
        areaLevel1: json["area_level_1"] ?? '',
        areaLevel2: json["area_level_2"] ?? '',
        areaLevel3: json["area_level_3"] ?? '',
        country: json["country"] ?? '',
        postalCode: json["postal_code"] ?? '',
        lat: json["lat"] ?? '',
        lng: json["lng"] ?? '',
        address: json["address"] ?? '',
        featured: json["featured"] ?? false,
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name ?? '',
        "google_place_id": googlePlaceId ?? '',
        "google_id": googleId ?? '',
        "locality": locality ?? '',
        "area_level_1": areaLevel1 ?? '',
        "area_level_2": areaLevel2 ?? '',
        "area_level_3": areaLevel3 ?? '',
        "country": country ?? '',
        "postal_code": postalCode ?? '',
        "lat": lat ?? '',
        "lng": lng ?? '',
        "address": address ?? '',
        "featured": featured ?? false,
      };
}
