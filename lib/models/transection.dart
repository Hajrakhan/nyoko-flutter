import 'dart:convert';

import 'package:nyoko/models/user.dart';

TransactionModel transactionModelFromJson(String str) =>
    TransactionModel.fromJson(json.decode(str));

String transactionModelToJson(TransactionModel data) =>
    json.encode(data.toJson());

class TransactionModel {
  String? currency;
  String? symbol;
  List<Transaction>? data;
  int? total;

  TransactionModel({this.currency, this.symbol, this.data, this.total});

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        currency: json["currency"],
        symbol: json["symbol"],
        total: json["total_price"],
        data: json["data"] == null
            ? []
            : List<Transaction>.from(
                json["data"]!.map((x) => Transaction.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "currency": currency,
        "symbol": symbol,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Transaction {
  int? id;
  int? user;
  int? photographer;
  BookingId? bookingId;
  int? amount;
  int? transactionFee;
  StatusId? typeId;
  StatusId? statusId;
  DateTime? created;
  DateTime? updated;

  Transaction({
    this.id,
    this.user,
    this.photographer,
    this.bookingId,
    this.amount,
    this.transactionFee,
    this.typeId,
    this.statusId,
    this.created,
    this.updated,
  });

  factory Transaction.fromRawJson(String str) =>
      Transaction.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json["id"],
        user: json["user"] == null ? null : json["user"],
        photographer: json["photographer"],
        bookingId: json["bookingId"] == null
            ? null
            : BookingId.fromJson(json["bookingId"]),
        amount: json["amount"],
        transactionFee: json["transaction_fee"],
        typeId:
            json["type_id"] == null ? null : StatusId.fromJson(json["type_id"]),
        statusId: json["status_id"] == null
            ? null
            : StatusId.fromJson(json["status_id"]),
        created:
            json["created"] == null ? null : DateTime.parse(json["created"]),
        updated:
            json["updated"] == null ? null : DateTime.parse(json["updated"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user": user,
        "photographer": photographer,
        "bookingId": bookingId?.toJson(),
        "amount": amount,
        "transaction_fee": transactionFee,
        "type_id": typeId?.toJson(),
        "status_id": statusId?.toJson(),
        "created": created?.toIso8601String(),
        "updated": updated?.toIso8601String(),
      };
}

class BookingId {
  int? id;
  Photographer? photographer;
  UserModel? user;
  bool? paymentStatus;
  DateTime? startDate;
  DateTime? endDate;
  BookingItemId? bookingItemId;
  String? about;
  int? bookingStatus;
  String? price;
  String? location;
  dynamic? lat;
  dynamic? lng;
  DateTime? created;
  DateTime? updated;
  StatusId? status;

  BookingId({
    this.id,
    this.photographer,
    this.user,
    this.paymentStatus,
    this.startDate,
    this.endDate,
    this.bookingItemId,
    this.about,
    this.bookingStatus,
    this.price,
    this.location,
    this.lat,
    this.lng,
    this.created,
    this.updated,
    this.status,
  });

  factory BookingId.fromRawJson(String str) =>
      BookingId.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BookingId.fromJson(Map<String, dynamic> json) => BookingId(
        id: json["id"],
        photographer: Photographer.fromJson(json["photographer"]),
        user: json["user"] == null ? null : UserModel.fromMap(json["user"]),
        paymentStatus: json["payment_status"],
        startDate: json["start_date"] == null
            ? null
            : DateTime.parse(json["start_date"]),
        endDate:
            json["end_date"] == null ? null : DateTime.parse(json["end_date"]),
        bookingItemId: json["bookingItem_id"] == null
            ? null
            : BookingItemId.fromJson(json["bookingItem_id"]),
        about: json["about"],
        bookingStatus: json["bookingStatus"],
        price: json["price"],
        location: json["location"],
        lat: json["lat"],
        lng: json["lng"],
        created:
            json["created"] == null ? null : DateTime.parse(json["created"]),
        updated:
            json["updated"] == null ? null : DateTime.parse(json["updated"]),
        status:
            json["status"] == null ? null : StatusId.fromJson(json["status"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "photographer": photographer?.toJson(),
        "user": user?.toJson(),
        "payment_status": paymentStatus,
        "start_date": startDate?.toIso8601String(),
        "end_date": endDate?.toIso8601String(),
        "bookingItem_id": bookingItemId?.toJson(),
        "about": about,
        "bookingStatus": bookingStatus,
        "price": price,
        "location": location,
        "lat": lat,
        "lng": lng,
        "created": created?.toIso8601String(),
        "updated": updated?.toIso8601String(),
        "status": status?.toJson(),
      };
}

class BookingItemId {
  int? id;
  String? name;
  int? catagoryId;
  int? photographerId;
  String? price;
  int? time;
  String? photos;
  String? description;
  String? coverImage;
  double? priceindigit;

  BookingItemId({
    this.id,
    this.name,
    this.catagoryId,
    this.photographerId,
    this.price,
    this.time,
    this.photos,
    this.description,
    this.coverImage,
    this.priceindigit,
  });

  factory BookingItemId.fromRawJson(String str) =>
      BookingItemId.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BookingItemId.fromJson(Map<String, dynamic> json) => BookingItemId(
        id: json["id"],
        name: json["name"],
        catagoryId: json["catagory_id"],
        photographerId: json["photographer_id"],
        price: json["price"],
        time: json["time"],
        photos: json["photos"],
        description: json["description"],
        coverImage: json["cover_image"],
        priceindigit: json["priceindigit"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "catagory_id": catagoryId,
        "photographer_id": photographerId,
        "price": price,
        "time": time,
        "photos": photos,
        "description": description,
        "cover_image": coverImage,
        "priceindigit": priceindigit,
      };
}

class Photographer {
  int? id;
  String? username;
  String? firstName;
  String? lastName;
  String? email;
  String? phone;
  int? currency;
  String? languages;
  String? homeLocation;
  String? gender;
  String? profilePhoto;
  String? coverPhoto;
  DateTime? dateBirth;
  dynamic availability;
  bool? published;
  String? camera;
  int? warning;
  String? about;
  bool? dataVerified;

  Photographer({
    this.id,
    this.username,
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.currency,
    this.languages,
    this.homeLocation,
    this.gender,
    this.profilePhoto,
    this.coverPhoto,
    this.dateBirth,
    this.availability,
    this.published,
    this.camera,
    this.warning,
    this.about,
    this.dataVerified,
  });

  factory Photographer.fromRawJson(String str) =>
      Photographer.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Photographer.fromJson(Map<String, dynamic> json) => Photographer(
        id: json["id"],
        username: json["username"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        currency: json["currency"],
        languages: json["languages"],
        homeLocation: json["home_location"],
        gender: json["gender"],
        profilePhoto: json["profile_photo"],
        coverPhoto: json["cover_photo"],
        dateBirth: json["date_birth"] == null
            ? null
            : DateTime.parse(json["date_birth"]),
        availability: json["availability"],
        published: json["published"],
        camera: json["camera"],
        warning: json["warning"],
        about: json["about"],
        dataVerified: json["data_verified"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "username": username,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "currency": currency,
        "languages": languages,
        "home_location": homeLocation,
        "gender": gender,
        "profile_photo": profilePhoto,
        "cover_photo": coverPhoto,
        "date_birth": dateBirth?.toIso8601String(),
        "availability": availability,
        "published": published,
        "camera": camera,
        "warning": warning,
        "about": about,
        "data_verified": dataVerified,
      };
}

class StatusId {
  int? id;
  String? name;
  String? description;
  bool? enabled;

  StatusId({
    this.id,
    this.name,
    this.description,
    this.enabled,
  });

  factory StatusId.fromRawJson(String str) =>
      StatusId.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory StatusId.fromJson(Map<String, dynamic> json) => StatusId(
        id: json["id"],
        name: json["name"],
        description: json["description"],
        enabled: json["enabled"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "enabled": enabled,
      };
}
