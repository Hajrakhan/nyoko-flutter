import 'package:qap/models/portfolio-images.dart';
import 'package:qap/not-used-screen/homescreen/models/map-location-category.dart';

class RecommendedLocation {
  int? totalCount;
  // List<int>? userInterests;
  int? likedCount;
  bool? userFound;
  final List<ExploreLocation>? locations;

  RecommendedLocation({
    this.totalCount,
    // this.userInterests,
    this.likedCount,
    this.userFound,
    this.locations,
  });

  factory RecommendedLocation.fromJson(Map<String, dynamic> json) =>
      RecommendedLocation(
          totalCount: json['count'] as int,
          // userInterests: (json['user_interests'] as List<dynamic>?)
          //         ?.map((e) => e as int)
          //         .toList() ??
          //     [],
          // likedCount: json['liked_count'] as int,
          // userFound: json['user_found'] as bool,
          locations: (json['locations'] as List<dynamic>?)
                  ?.map((item) => ExploreLocation.fromJson(item))
                  .toList() ??
              []);
}

class LocationResponse {
  final ExploreLocation location;

  LocationResponse({
    required this.location,
  });

  factory LocationResponse.fromJson(Map<String, dynamic> json) =>
      LocationResponse(
        location: ExploreLocation.fromJson(json['location']),
      );
}

class ExploreLocation {
  final String id;
  final String slug;
  final String name;
  final String? description;
  final String? address;
  final double latitude;
  final double longitude;
  final bool isFeatured;
  final List<PortfolioImage> images;
  bool? isGooglePlace;
  MapLocationCategory? category;
  bool saved;
  bool visited;
  String? googlePlacesId;
  double? averageRating;
  int? totalReview;
  String? googleRating;
  int? viewsCount;

  ExploreLocation(
      {required this.id,
      this.category,
      required this.slug,
      this.googleRating,
      required this.name,
      this.isGooglePlace,
      this.description,
      this.address,
      required this.latitude,
      required this.longitude,
      required this.isFeatured,
      required this.images,
      this.googlePlacesId,
      this.saved = false,
      this.visited = false,
      this.averageRating,
      this.totalReview,
      this.viewsCount});

  factory ExploreLocation.fromJson(Map<String, dynamic> json) =>
      ExploreLocation(
        id: json['id'].toString(),
        slug: json['slug'] as String,
        googleRating: json['google_rating'] ?? "0.0",
        name: json['name'] as String,
        category: MapLocationCategory.fromJson(json['category']),
        googlePlacesId:
            json['google_places_id'] ?? "ChIJM42zEMjdRT4Rq3oLah_EtPE",
        description: json['description'] ?? "",
        address: json['address'] ?? "",
        latitude: json['latitude'] is double
            ? json['latitude']
            : double.tryParse(json['latitude'].toString()) ?? 0.0,
        longitude: json['longitude'] is double
            ? json['longitude']
            : double.tryParse(json['longitude'].toString()) ?? 0.0,
        isFeatured: json['is_featured'] ?? false,
        images: (json['images'] as List<dynamic>?)
                ?.map((e) => PortfolioImage.fromMap(e as Map<String, dynamic>))
                .toList() ??
            [],
        saved: json['is_saved'] ?? false,
        visited: json['is_visited'] ?? false,
        averageRating: json['average_rating'] ?? 0.0,
        totalReview: json['total_reviews'] ?? 0,
        viewsCount: json['views_count'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'name': name,
        'description': description,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'is_featured': isFeatured,
        'images': images.map((e) => e.toMap()).toList(),
        'liked': saved,
        'is_visited': visited,
      };
}
