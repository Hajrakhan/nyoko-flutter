import 'package:nyoko/not-used-screen/homescreen/models/mapLocation.dart';

class ItineraryResponse {
  final List<Itinerary> itineraries;
  final int count;

  ItineraryResponse({
    required this.itineraries,
    required this.count,
  });

  factory ItineraryResponse.fromJson(Map<String, dynamic> json) {
    return ItineraryResponse(
      itineraries: (json['itineraries'] as List)
          .map((item) => Itinerary.fromJson(item))
          .toList(),
      count: json['count'] as int,
    );
  }
}

class Itinerary {
  final int id;
  final String name;
  final String action;
  final String budget;
  final String categoryName;
  final String userName;
  final List<ItineraryLocation> locations;
  final DateTime dateCreated;
  final int duration;
  final String spacificInstructions;
  final String caution;
  final String withWho;
  final int category;
  final int user;

  Itinerary({
    required this.id,
    required this.duration,
    required this.spacificInstructions,
    required this.caution,
    required this.withWho,
    required this.category,
    required this.user,
    required this.name,
    required this.action,
    required this.budget,
    required this.categoryName,
    required this.userName,
    required this.locations,
    required this.dateCreated,
  });

  factory Itinerary.fromJson(Map<String, dynamic> json) {
    return Itinerary(
      id: json['id'] as int,
      name: json['name'] as String,
      action: json['action'] as String,
      budget: json['budget'] as String,
      categoryName: json['category_name'] as String,
      userName: json['user_name'] as String,
      locations: (json['locations'] as List)
          .map((item) => ItineraryLocation.fromJson(item))
          .toList(),
      dateCreated: DateTime.parse(json['date_created'] as String),
      duration: json['duration'] as int,
      spacificInstructions: json['spacific_instructions'] as String,
      caution: json['caution'] as String,
      withWho: json['with_who'] as String,
      category: json['category'] as int,
      user: json['user'] as int,
    );
  }
}

class ItineraryLocation {
  final int id;
  final ExploreLocation location;

  final int order;

  ItineraryLocation({
    required this.id,
    required this.location,
    required this.order,
  });

  factory ItineraryLocation.fromJson(Map<String, dynamic> json) {
    return ItineraryLocation(
      id: json['id'] as int,
      location: ExploreLocation.fromJson(json['location']),
      order: json['order'] as int,
    );
  }
}
