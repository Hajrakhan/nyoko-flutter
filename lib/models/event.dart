class Event {
  final int id;
  final String title;
  final String slug;
  final String? description;
  final EventLocation? location;
  final DateTime startDate;
  final DateTime endDate;
  final String? ticketPrice;
  final int? totalCapacity;
  final int? ticketsSold;
  final int? ticketsAvailable;
  final bool isSoldOut;
  final bool isUpcoming;
  final String? status;
  final EventImage? image;
  final EventImage? coverImage;
  final List<String>? tags;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final double? distanceKm; // For near-me endpoint

  Event({
    required this.id,
    required this.title,
    required this.slug,
    this.description,
    this.location,
    required this.startDate,
    required this.endDate,
    this.ticketPrice,
    this.totalCapacity,
    this.ticketsSold,
    this.ticketsAvailable,
    required this.isSoldOut,
    required this.isUpcoming,
    this.status,
    this.image,
    this.coverImage,
    this.tags,
    this.createdAt,
    this.updatedAt,
    this.distanceKm,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as int,
      title: json['title'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      location: json['location'] != null
          ? EventLocation.fromJson(json['location'] as Map<String, dynamic>)
          : null,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      ticketPrice: json['ticket_price'] as String?,
      totalCapacity: json['total_capacity'] as int?,
      ticketsSold: json['tickets_sold'] as int?,
      ticketsAvailable: json['tickets_available'] as int?,
      isSoldOut: json['is_sold_out'] as bool? ?? false,
      isUpcoming: json['is_upcoming'] as bool? ?? false,
      status: json['status'] as String?,
      image: json['image'] != null
          ? EventImage.fromJson(json['image'] as Map<String, dynamic>)
          : null,
      coverImage: json['cover_image'] != null
          ? EventImage.fromJson(json['cover_image'] as Map<String, dynamic>)
          : null,
      tags:
          json['tags'] != null ? List<String>.from(json['tags'] as List) : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      distanceKm: json['distance_km'] != null
          ? (json['distance_km'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'slug': slug,
      'description': description,
      'location': location?.toJson(),
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'ticket_price': ticketPrice,
      'total_capacity': totalCapacity,
      'tickets_sold': ticketsSold,
      'tickets_available': ticketsAvailable,
      'is_sold_out': isSoldOut,
      'is_upcoming': isUpcoming,
      'status': status,
      'image': image?.toJson(),
      'cover_image': coverImage?.toJson(),
      'tags': tags,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'distance_km': distanceKm,
    };
  }
}

class EventLocation {
  final int id;
  final String name;
  final String? address;
  final String? latitude;
  final String? longitude;

  EventLocation({
    required this.id,
    required this.name,
    this.address,
    this.latitude,
    this.longitude,
  });

  factory EventLocation.fromJson(Map<String, dynamic> json) {
    return EventLocation(
      id: json['id'] as int,
      name: json['name'] as String,
      address: json['address'] as String?,
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

class EventImage {
  final String? url;
  int? id;
  int? userId;
  String? type;
  String? file;
  String? thumbnail;
  String? details;
  bool? featured;
  List<String>? tags;
  String? dateCreated;

  EventImage({
    this.url,
    this.userId,
    this.type,
    this.file,
    this.thumbnail,
    this.details,
    this.featured,
    this.tags,
    this.dateCreated,
  });

  factory EventImage.fromJson(Map<String, dynamic> json) {
    return EventImage(
      url: json['url'] as String?,
      thumbnail: json['thumbnail'] as String?,
      userId: json['user_id'] as int?,
      type: json['type'] as String?,
      file: json['file'] as String?,
      details: json['details'] as String?,
      featured: json['featured'] as bool?,
      tags: json['tags'] as List<String>?,
      dateCreated: json['date_created'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'thumbnail': thumbnail,
    };
  }
}

class EventsResponse {
  final List<Event> events;
  final int count;
  final double? radiusKm;
  final Map<String, dynamic>? userLocation;

  EventsResponse({
    required this.events,
    required this.count,
    this.radiusKm,
    this.userLocation,
  });

  factory EventsResponse.fromJson(Map<String, dynamic> json) {
    return EventsResponse(
      events: (json['events'] as List<dynamic>?)
              ?.map((e) => Event.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      count: json['count'] as int? ?? 0,
      radiusKm: json['radius_km'] != null
          ? (json['radius_km'] as num).toDouble()
          : null,
      userLocation: json['user_location'] as Map<String, dynamic>?,
    );
  }
}
