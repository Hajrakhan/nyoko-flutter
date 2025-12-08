import 'package:qpc/not-used-screen/homescreen/models/mapLocation.dart';

class LocationCollection {
  final int id;
  final String name;
  final bool isDefault;
  final int savedLocationsCount;
  final DateTime? dateCreated;
  final DateTime? dateUpdated;

  const LocationCollection({
    required this.id,
    required this.name,
    required this.isDefault,
    required this.savedLocationsCount,
    this.dateCreated,
    this.dateUpdated,
  });

  factory LocationCollection.fromJson(Map<String, dynamic> json) {
    return LocationCollection(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id'].toString()) ?? 0,
      name: (json['name'] ?? '').toString(),
      isDefault: json['is_default'] == true,
      savedLocationsCount: json['saved_locations_count'] is int
          ? json['saved_locations_count'] as int
          : int.tryParse(json['saved_locations_count']?.toString() ?? '') ?? 0,
      dateCreated: _parseDate(json['date_created']),
      dateUpdated: _parseDate(json['date_updated']),
    );
  }

  LocationCollection copyWith({
    String? name,
    bool? isDefault,
    int? savedLocationsCount,
    DateTime? dateCreated,
    DateTime? dateUpdated,
  }) {
    return LocationCollection(
      id: id,
      name: name ?? this.name,
      isDefault: isDefault ?? this.isDefault,
      savedLocationsCount: savedLocationsCount ?? this.savedLocationsCount,
      dateCreated: dateCreated ?? this.dateCreated,
      dateUpdated: dateUpdated ?? this.dateUpdated,
    );
  }
}

class SavedLocationItem {
  final int id;
  final int collectionId;
  final ExploreLocation location;
  final DateTime? dateCreated;

  SavedLocationItem({
    required this.id,
    required this.collectionId,
    required this.location,
    this.dateCreated,
  });

  factory SavedLocationItem.fromJson(Map<String, dynamic> json) {
    final collection = json['collection'] as Map<String, dynamic>? ?? {};
    return SavedLocationItem(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id'].toString()) ?? 0,
      collectionId: collection['id'] is int
          ? collection['id'] as int
          : int.tryParse(collection['id']?.toString() ?? '') ?? 0,
      location: ExploreLocation.fromJson(json['location']),
      dateCreated: _parseDate(json['date_created']),
    );
  }
}

class CollectionLocationsPage {
  final LocationCollection? collection;
  final List<SavedLocationItem> results;
  final int count;
  final int page;
  final int pageSize;
  final int totalPages;
  final bool hasNext;
  final bool hasPrevious;

  CollectionLocationsPage({
    required this.collection,
    required this.results,
    required this.count,
    required this.page,
    required this.pageSize,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrevious,
  });

  factory CollectionLocationsPage.fromJson(Map<String, dynamic> json) {
    return CollectionLocationsPage(
      collection: json['collection'] != null
          ? LocationCollection.fromJson(
              json['collection'] as Map<String, dynamic>,
            )
          : null,
      results: (json['results'] as List<dynamic>? ?? [])
          .map((item) => SavedLocationItem.fromJson(item))
          .toList(),
      count: json['count'] is int
          ? json['count'] as int
          : int.tryParse(json['count']?.toString() ?? '') ?? 0,
      page: json['page'] is int
          ? json['page'] as int
          : int.tryParse(json['page']?.toString() ?? '') ?? 1,
      pageSize: json['page_size'] is int
          ? json['page_size'] as int
          : int.tryParse(json['page_size']?.toString() ?? '') ?? 20,
      totalPages: json['total_pages'] is int
          ? json['total_pages'] as int
          : int.tryParse(json['total_pages']?.toString() ?? '') ?? 1,
      hasNext: json['has_next'] == true,
      hasPrevious: json['has_previous'] == true,
    );
  }
}

DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  return DateTime.tryParse(value.toString());
}














