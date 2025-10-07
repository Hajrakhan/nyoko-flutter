import 'package:nyoko/models/file.dart';
import 'package:nyoko/models/portfolio-images.dart';

class RecommendedLocation {
  int? totalCount;
  List<int>? userInterests;
  int? likedCount;
  bool? userFound;
  final List<ExploreLocation>? locations;

  RecommendedLocation({
    this.totalCount,
    this.userInterests,
    this.likedCount,
    this.userFound,
    this.locations,
  });

  factory RecommendedLocation.fromJson(Map<String, dynamic> json) =>
      RecommendedLocation(
          totalCount: json['total_count'] as int,
          userInterests: (json['user_interests'] as List<dynamic>?)
                  ?.map((e) => e as int)
                  .toList() ??
              [],
          likedCount: json['liked_count'] as int,
          userFound: json['user_found'] as bool,
          locations: (json['locations'] as List<dynamic>?)
                  ?.map((item) => ExploreLocation.fromJson(item))
                  .toList() ??
              []);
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

  bool liked;
  String? googlePlacesId;

  ExploreLocation({
    required this.id,
    required this.slug,
    required this.name,
    this.description,
    this.address,
    required this.latitude,
    required this.longitude,
    required this.isFeatured,
    required this.images,
    this.googlePlacesId,
    this.liked = false,
  });

  factory ExploreLocation.fromJson(Map<String, dynamic> json) =>
      ExploreLocation(
        id: json['id'].toString(),
        slug: json['slug'] as String,
        name: json['name'] as String,
        googlePlacesId:
            json['google_places_id'] ?? "ChIJM42zEMjdRT4Rq3oLah_EtPE",
        description: json['description'] ?? "",
        address: json['address'] ?? "",
        latitude: (double.parse(json['latitude'])).toDouble(),
        longitude: (double.parse(json['longitude'])).toDouble(),
        isFeatured: json['is_featured'] as bool,
        images: (json['images'] as List<dynamic>?)
                ?.map((e) => PortfolioImage.fromMap(e as Map<String, dynamic>))
                .toList() ??
            [],
        liked: json['liked'] ?? false,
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
        'liked': liked,
      };
}
