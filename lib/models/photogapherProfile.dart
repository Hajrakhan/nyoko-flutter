// To parse this JSON data, do
//
//     final photographerFullProfile = photographerFullProfileFromMap(jsonString);

import 'dart:convert';

import 'package:nyoko/models/portfolio.dart';

ReviewByUserId reviewByUserIdFromJson(String str) =>
    ReviewByUserId.fromJson(json.decode(str));

String reviewByUserIdToJson(ReviewByUserId data) => json.encode(data.toJson());

class ReviewByUserId {
  List<Review>? photographer;
  List<Review>? user;

  ReviewByUserId({
    this.photographer,
    this.user,
  });

  factory ReviewByUserId.fromJson(Map<String, dynamic> json) => ReviewByUserId(
        photographer: json["photographer"] == null
            ? []
            : List<Review>.from(
                json["photographer"]!.map((x) => Review.fromMap(x))),
        user: json["user"] == null
            ? []
            : List<Review>.from(json["user"]!.map((x) => Review.fromMap(x))),
      );

  Map<String, dynamic> toJson() => {
        "photographer": photographer == null
            ? []
            : List<dynamic>.from(photographer!.map((x) => x)),
        "user":
            user == null ? [] : List<dynamic>.from(user!.map((x) => x.toMap())),
      };
}

class Review {
  Review({
    this.id,
    this.bookingId,
    this.userId,
    this.photographerId,
    this.rating,
    this.photographerRating,
    this.review,
    this.reviewReply,
    this.created,
  });

  int? id;
  int? bookingId;
  PhotographerFullProfile? userId;
  PhotographerFullProfile? photographerId;
  int? rating;
  String? review;
  String? reviewReply;
  DateTime? created;
  int? photographerRating;

  factory Review.fromMap(Map<String, dynamic> json) => Review(
        id: json["id"],
        bookingId: json["booking_id"],
        userId: json["user_id"] == null
            ? null
            : PhotographerFullProfile.fromMap(json["user_id"]),
        photographerId: json["photographer_id"] == null
            ? null
            : PhotographerFullProfile.fromMap(json["photographer_id"]),
        rating: json["rating"],
        photographerRating: json["photographer_rating"],
        review: json["review"],
        reviewReply: json["reply"],
        created:
            json["created"] == null ? null : DateTime.parse(json["created"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "booking_id": bookingId,
        "user_id": userId?.toMap(),
        "photographer_id": photographerId?.toMap(),
        "rating": rating,
        "review": review,
        "created": created?.toIso8601String(),
      };
}

//post a review
class CreateReview {
  CreateReview({
    required this.bookingId,
    required this.userId,
    required this.photographerId,
    required this.rating,
    required this.review,
  });

  int bookingId;
  int userId;
  int photographerId;
  int rating;
  String review;

  factory CreateReview.fromJson(String str) =>
      CreateReview.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory CreateReview.fromMap(Map<String, dynamic> json) => CreateReview(
        bookingId: json["booking_id"],
        userId: json["user_id"],
        photographerId: json["photographer_id"],
        rating: json["rating"],
        review: json["review"],
      );

  Map<String, dynamic> toMap() => {
        "booking_id": bookingId,
        "user_id": userId,
        "photographer_id": photographerId,
        "rating": rating,
        "review": review,
      };
}

class PhotographerFullProfile {
  PhotographerFullProfile(
      {this.id,
      this.username,
      this.firstName,
      this.lastName,
      this.email,
      this.phone,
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
      this.bookingItems,
      this.portfolioImages,
      this.reviews,
      this.totalReviews,
      this.totalRating,
      this.busyHours,
      this.totalReviewsAsUser,
      this.totalRatingAsUser,
      this.maxPrice,
      this.minPrice,
      this.reviewsAsUser,
      this.userSettings});

  int? id;
  String? username;
  String? firstName;
  String? lastName;
  String? email;
  String? phone;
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
  List<BookingItem>? bookingItems;
  List<PortfolioImage>? portfolioImages;
  List<Review>? reviews;
  int? totalReviews;
  double? totalRating;
  List<BusyHours>? busyHours;
  int? totalReviewsAsUser;
  double? totalRatingAsUser;
  List<Review>? reviewsAsUser;
  String? minPrice;
  String? maxPrice;
  UserSettings? userSettings;

  factory PhotographerFullProfile.fromJson(String str) =>
      PhotographerFullProfile.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory PhotographerFullProfile.fromMap(Map<String, dynamic> json) => PhotographerFullProfile(
      id: json["id"],
      username: json["username"],
      firstName: json["first_name"],
      lastName: json["last_name"],
      email: json["email"],
      phone: json["phone"],
      languages: json["languages"],
      homeLocation: json["home_location"],
      gender: json["gender"],
      profilePhoto: json["profile_photo"],
      coverPhoto: json["cover_photo"],
      minPrice: json["minPrice"].toString(),
      maxPrice: json["maxPrice"].toString(),
      dateBirth: json["date_birth"] == null
          ? null
          : DateTime.parse(json["date_birth"]),
      availability: json["availability"],
      published: json["published"],
      camera: json["camera"],
      warning: json["warning"],
      about: json["about"],
      dataVerified: json["data_verified"],
      bookingItems: json["booking_items"] == null
          ? []
          : List<BookingItem>.from(
              json["booking_items"]!.map((x) => BookingItem.fromMap(x))),
      portfolioImages: json["portfolio_images"] == null
          ? []
          : List<PortfolioImage>.from(
              json["portfolio_images"]!.map((x) => PortfolioImage.fromMap(x))),
      totalReviewsAsUser: json["total_reviews_as_user"] ?? 0,
      totalRatingAsUser: json["total_rating_as_user"]?.toDouble() ?? 0.0,
      reviewsAsUser: json["reviews_as_user"] == null
          ? []
          : List<Review>.from(
              json["reviews_as_user"]!.map((x) => Review.fromMap(x))),
      reviews: json["reviews"] == null
          ? []
          : List<Review>.from(json["reviews"]!.map((x) => Review.fromMap(x))),
      totalReviews: json["total_reviews"],
      userSettings: json["user_settings"] != null
          ? UserSettings.fromMap(json["user_settings"])
          : null,
      totalRating:
          json["total_rating"] == null ? 0.0 : json["total_rating"]?.toDouble(),
      busyHours: json["busy_hours"] == null
          ? []
          : List<BusyHours>.from(
              json["busy_hours"]!.map((x) => BusyHours.fromMap(x))));

  Map<String, dynamic> toMap() => {
        "id": id,
        "username": username,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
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
        "booking_items": bookingItems == null
            ? []
            : List<dynamic>.from(bookingItems!.map((x) => x.toMap())),
        "portfolio_images": portfolioImages == null
            ? []
            : List<dynamic>.from(portfolioImages!.map((x) => x.toMap())),
        "reviews": reviews == null
            ? []
            : List<dynamic>.from(reviews!.map((x) => x.toMap())),
        "total_reviews": totalReviews,
        "total_rating": totalRating,
      };
}

class BookingItem {
  BookingItem(
      {this.id,
      this.name,
      this.catagoryId,
      this.photographerId,
      this.price,
      this.priceindigits,
      this.time,
      this.photos,
      this.description,
      this.coverImage,
      this.bookingLocations,
      this.portfolioImages});

  int? id;
  String? name;
  CatagoryId? catagoryId;
  int? photographerId;
  String? price;
  String? priceindigits;

  int? time;
  String? photos;
  String? description;
  String? coverImage;
  List<BookingLocation>? bookingLocations;
  List<PortfolioModel>? portfolioImages;

  factory BookingItem.fromJson(String str) =>
      BookingItem.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory BookingItem.fromMap(Map<String, dynamic> json) => BookingItem(
        id: json["id"],
        name: json["name"],
        catagoryId: json["catagory_id"] == null
            ? null
            : CatagoryId.fromMap(json["catagory_id"]),
        photographerId: json["photographer_id"],
        price: json["price"],
        priceindigits: json["priceindigit"].toString(),
        time: json["time"],
        photos: json["photos"],
        description: json["description"],
        coverImage: json["cover_image"],
        portfolioImages: List<PortfolioModel>.from(
            json["related_images"].map((item) => PortfolioModel.fromMap(item))),
        bookingLocations: json["booking_locations"] == null
            ? []
            : List<BookingLocation>.from(json["booking_locations"]!
                .map((x) => BookingLocation.fromMap(x))),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "catagory_id": catagoryId?.toMap(),
        "photographer_id": photographerId,
        "price": price,
        "time": time,
        "photos": photos,
        "description": description,
        "cover_image": coverImage,
        "booking_locations": bookingLocations == null
            ? []
            : List<dynamic>.from(bookingLocations!.map((x) => x.toMap())),
      };
}

class UserSettings {
  UserSettings({this.id, this.user, this.idCard, this.portfolioPDF});

  int? id;
  int? user;
  String? idCard;
  String? portfolioPDF;

  factory UserSettings.fromJson(String str) =>
      UserSettings.fromMap(json.decode(str));

  factory UserSettings.fromMap(Map<String, dynamic> json) => UserSettings(
        id: json["id"],
        user: json["user"],
        idCard: json["national_id_card"],
        portfolioPDF: json["pdf_portfolio"],
      );
}

class BookingLocation {
  BookingLocation({
    this.id,
    this.bookingItem,
    this.bookingLocationLocationId,
    this.address,
    this.lat,
    this.lng,
    this.locationId,
  });

  int? id;
  int? bookingItem;
  int? bookingLocationLocationId;
  String? address;
  String? lat;
  String? lng;
  LocationId? locationId;

  factory BookingLocation.fromJson(String str) =>
      BookingLocation.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory BookingLocation.fromMap(Map<String, dynamic> json) => BookingLocation(
        id: json["id"],
        bookingItem: json["booking_item"],
        bookingLocationLocationId: json["location_id"],
        address: json["address"],
        lat: json["lat"],
        lng: json["lng"],
        locationId: json["Location_id"] == null
            ? null
            : LocationId.fromMap(json["Location_id"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "booking_item": bookingItem,
        "location_id": bookingLocationLocationId,
        "address": address,
        "lat": lat,
        "lng": lng,
        "Location_id": locationId?.toMap(),
      };
}

class LocationId {
  LocationId({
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

  factory LocationId.fromJson(String str) =>
      LocationId.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory LocationId.fromMap(Map<String, dynamic> json) => LocationId(
        id: json["id"],
        name: json["name"],
        googlePlaceId: json["google_place_id"],
        googleId: json["google_id"],
        locality: json["locality"],
        areaLevel1: json["area_level_1"],
        areaLevel2: json["area_level_2"],
        areaLevel3: json["area_level_3"],
        country: json["country"],
        postalCode: json["postal_code"],
        lat: json["lat"],
        lng: json["lng"],
        address: json["address"],
        featured: json["featured"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "google_place_id": googlePlaceId,
        "google_id": googleId,
        "locality": locality,
        "area_level_1": areaLevel1,
        "area_level_2": areaLevel2,
        "area_level_3": areaLevel3,
        "country": country,
        "postal_code": postalCode,
        "lat": lat,
        "lng": lng,
        "address": address,
        "featured": featured,
      };
}

class CatagoryId {
  CatagoryId({
    this.id,
    this.name,
    this.description,
  });

  int? id;
  String? name;
  String? description;

  factory CatagoryId.fromJson(String str) =>
      CatagoryId.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory CatagoryId.fromMap(Map<String, dynamic> json) => CatagoryId(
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

class BusyHours {
  int bookingId;
  DateTime startDateTime;
  DateTime endDateTime;

  BusyHours({
    required this.bookingId,
    required this.startDateTime,
    required this.endDateTime,
  });

  factory BusyHours.fromJson(String str) => BusyHours.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory BusyHours.fromMap(Map<String, dynamic> json) => BusyHours(
        bookingId: json["booking_id"],
        startDateTime: DateTime.parse(json["start_date"]),
        endDateTime: DateTime.parse(json["end_date"]),
      );

  Map<String, dynamic> toMap() => {
        "booking_id": bookingId,
        "start_date": startDateTime.toIso8601String(),
        "end_date": endDateTime.toIso8601String(),
      };
}
