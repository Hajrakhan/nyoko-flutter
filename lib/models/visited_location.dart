import 'package:qpc/not-used-screen/homescreen/models/mapLocation.dart';

class VisitedLocation {
  final int id;
  final ExploreLocation location;
  final DateTime? visitedAt;

  VisitedLocation({
    required this.id,
    required this.location,
    this.visitedAt,
  });

  factory VisitedLocation.fromJson(Map<String, dynamic> json) {
    return VisitedLocation(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      location: ExploreLocation.fromJson(json['location']),
      visitedAt: json['visited_at'] != null
          ? DateTime.tryParse(json['visited_at'])
          : null,
    );
  }
}


