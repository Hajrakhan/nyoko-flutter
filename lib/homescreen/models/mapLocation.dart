import 'package:nyoko/models/file.dart';
import 'package:nyoko/models/portfolio-images.dart';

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
  final bool liked;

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
    this.liked = false,
  });

  factory ExploreLocation.fromJson(Map<String, dynamic> json) =>
      ExploreLocation(
        id: json['id'].toString(),
        slug: json['slug'] as String,
        name: json['name'] as String,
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
