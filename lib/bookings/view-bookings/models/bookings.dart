import 'dart:convert';

import 'package:nyoko/models/user.dart';

List<BookingModel> bookingModelFromJson(String str) {
  dynamic jsonData = json.decode(str);

  if (jsonData is List) {
    // If jsonData is a List, map each element to BookingModel
    return List<BookingModel>.from(
        jsonData.map((x) => BookingModel.fromMap(x)));
  } else if (jsonData is Map<String, dynamic>) {
    // If jsonData is a single object, create a List with a single BookingModel
    return [BookingModel.fromMap(jsonData)];
  } else {
    // Handle other cases as needed, such as throwing an exception
    throw const FormatException("Invalid JSON format");
  }
}

String bookingModelToJson(List<BookingModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toMap())));

class BookingModel {
  BookingModel(
      {this.id,
      this.photographer,
      this.user,
      this.paymentStatus,
      required this.startDate,
      required this.endDate,
      this.bookingItemId,
      this.about,
      this.price,
      this.priceindigit,
      this.bookingStatus,
      this.bookingLocation,
      this.created,
      this.lat,
      this.lng,
      this.booking_id,
      this.updated,
      this.bookingItemInt,
      this.userCurrencyPrice,
      this.photographerCurrencyPrice,
      this.revisedForm,
      this.dispute});

  int? id;
  int? booking_id;
  UserModel? photographer;
  UserModel? user;
  bool? paymentStatus;
  DateTime? startDate;
  DateTime? endDate;
  BookingItemBookingModel? bookingItemId;
  int? bookingItemInt;

  String? about;
  String? price;
  String? priceindigit;
  BookingStatus? bookingStatus;
  String? bookingLocation;
  //created and updated
  DateTime? created;
  DateTime? updated;
  String? lat;
  String? lng;
  bool? dispute;
  int? photographerCurrencyPrice;
  int? userCurrencyPrice;
  int? revisedForm;

  factory BookingModel.fromMap(Map<String, dynamic> json) => BookingModel(
        id: json["id"],
        photographer: json["photographer"] == null
            ? null
            : UserModel.fromMap(json["photographer"]),
        revisedForm: json["revised_from"],
        user: json["user"] == null ? null : UserModel.fromMap(json["user"]),
        paymentStatus: json["payment_status"],
        startDate: json["start_date"] != null
            ? DateTime.parse(json["start_date"])
            : null,
        endDate:
            json["end_date"] != null ? DateTime.parse(json["end_date"]) : null,
        bookingItemId:
            json["bookingItem_id"] == null || json["bookingItem_id"] is int
                ? null
                : BookingItemBookingModel.fromMap(json["bookingItem_id"] ?? {}),
        about: json["about"],
        bookingItemInt:
            json["bookingItem_id"] is int ? json["bookingItem_id"] : null,
        dispute: json["dispute"],
        price: json["price"],
        priceindigit: json["priceindigit"].toString(),
        bookingStatus: json["status"] == null
            ? null
            : BookingStatus.fromMap(json["status"]),
        bookingLocation: json["location"] ?? "",
        lat: json["lat"] ?? "",
        lng: json["lng"] ?? "",
        updated:
            json["updated"] == null ? null : DateTime.parse(json["updated"]),
        userCurrencyPrice: json["user_currency_price"],
        photographerCurrencyPrice: json["photographer_currency_price"],
      );

  Map<String, dynamic> toMap() => {
        "start_date": startDate!.toIso8601String(),
        "end_date": endDate!.toIso8601String(),
        "location": bookingLocation,
        "bookingItem_id":
            bookingItemId == null ? bookingItemInt : bookingItemId?.id as int,
        "about": about,
        "price": price,
        "priceindigit": priceindigit,
        "lat": lat,
        "lng": lng,
        "booking_id": booking_id,
      };
}

class BookingStatus {
  BookingStatus({
    required this.id,
    required this.name,
    this.description,
  });

  final int id;
  String name;
  String? description;

  factory BookingStatus.fromJson(String str) =>
      BookingStatus.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory BookingStatus.fromMap(Map<String, dynamic> json) => BookingStatus(
        id: json["id"],
        name: json["name"],
        description: json["description"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "description": description,
      };
}

class BookingCatagory {
  int id;
  String name;
  String description;

  BookingCatagory(
      {required this.name, required this.description, required this.id});

  factory BookingCatagory.fromJson(String str) =>
      BookingCatagory.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory BookingCatagory.fromMap(Map<String, dynamic> json) => BookingCatagory(
        id: json["id"],
        name: json["name"],
        description: json["description"] ?? "",
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "description": description,
      };
}

class BookingItemBookingModel {
  BookingItemBookingModel({
    this.id,
    this.name,
    this.catagoryId,
    this.photographerId,
    this.price,
    this.priceindigit,
    this.time,
    this.photos,
    this.description,
    this.coverImage,
  });

  int? id;
  String? name;
  int? catagoryId;
  int? photographerId;
  String? price;
  String? priceindigit;
  int? time;
  String? photos;
  String? description;
  String? coverImage;

  BookingItemBookingModel copyWith({
    int? id,
    String? name,
    int? catagoryId,
    int? photographerId,
    String? price,
    String? priceindigit,
    int? time,
    String? photos,
    String? description,
    String? coverImage,
  }) =>
      BookingItemBookingModel(
        id: id ?? this.id,
        name: name ?? this.name,
        catagoryId: catagoryId ?? this.catagoryId,
        photographerId: photographerId ?? this.photographerId,
        price: price ?? this.price,
        priceindigit: priceindigit ?? this.priceindigit,
        time: time ?? this.time,
        photos: photos ?? this.photos,
        description: description ?? this.description,
        coverImage: coverImage ?? this.coverImage,
      );

  factory BookingItemBookingModel.fromJson(String str) =>
      BookingItemBookingModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory BookingItemBookingModel.fromMap(Map<String, dynamic> json) =>
      BookingItemBookingModel(
        id: json["id"],
        name: json["name"],
        catagoryId: json["catagory_id"],
        photographerId: json["photographer_id"],
        price: json["price"],
        priceindigit: json["priceindigit"].toString(),
        time: json["time"],
        photos: json["photos"],
        description: json["description"],
        coverImage: json["cover_image"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "catagory_id": catagoryId,
        "photographer_id": photographerId,
        "price": price,
        "time": time,
        "photos": photos,
        "description": description,
        "cover_image": coverImage,
      };
}

class BookingModelCodec extends Codec<Map<String, BookingModel>, String> {
  @override
  Converter<String, Map<String, BookingModel>> get decoder => _Decoder();

  @override
  Converter<Map<String, BookingModel>, String> get encoder => _Encoder();
}

class _Decoder extends Converter<String, Map<String, BookingModel>> {
  @override
  Map<String, BookingModel> convert(String input) {
    final Map<String, dynamic> json = jsonDecode(input);
    return json.map((key, value) => MapEntry(key, BookingModel.fromMap(value)));
  }
}

class _Encoder extends Converter<Map<String, BookingModel>, String> {
  @override
  String convert(Map<String, BookingModel> input) {
    final json = input.map((key, value) => MapEntry(key, value.toMap()));
    return jsonEncode(json);
  }
}
