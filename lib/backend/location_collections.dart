import 'dart:convert';

import 'package:qpc/Utils/functions/api.dart';
import 'package:qpc/models/location_collection.dart';

class LocationCollectionsApi {
  static const String _basePath = '/files';

  Future<List<LocationCollection>> getCollections() async {
    final response = await ApiWrapper.get(
      '$_basePath/collections/',
      isauthenticated: true,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
      return data
          .map((item) => LocationCollection.fromJson(
                item as Map<String, dynamic>,
              ))
          .toList();
    }
    throw Exception('Failed to load collections (${response.statusCode})');
  }

  Future<LocationCollection> createCollection(String name) async {
    final response = await ApiWrapper.post(
      '$_basePath/collections/',
      body: {'name': name},
      isauthenticated: true,
    );

    if (response.statusCode == 201) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      return LocationCollection.fromJson(data);
    }
    throw Exception(
        'Unable to create collection (${response.statusCode}): ${response.body}');
  }

  Future<LocationCollection> updateCollection(int id, String name) async {
    final response = await ApiWrapper.put(
      '$_basePath/collections/$id/',
      body: {'name': name},
      isauthenticated: true,
    );
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      return LocationCollection.fromJson(data);
    }
    throw Exception(
        'Unable to update collection (${response.statusCode}): ${response.body}');
  }

  Future<void> deleteCollection(int id) async {
    final response = await ApiWrapper.delete(
      '$_basePath/collections/$id/',
      isauthenticated: true,
    );

    if (response.statusCode == 200) return;
    throw Exception(
        'Unable to delete collection (${response.statusCode}): ${response.body}');
  }

  Future<CollectionLocationsPage> getCollectionLocations(
    int collectionId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await ApiWrapper.get(
      '$_basePath/collections/$collectionId/locations/?page=$page&page_size=$pageSize',
      isauthenticated: true,
    );

    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      return CollectionLocationsPage.fromJson(data);
    }
    throw Exception(
        'Unable to load saved locations (${response.statusCode}): ${response.body}');
  }

  Future<bool> saveLocation({
    required int locationId,
    int? collectionId,
    required bool save,
  }) async {
    final payload = {
      'location_id': locationId,
      'action': save ? 'save' : 'unsave',
      if (collectionId != null && collectionId != 0)
        'collection_id': collectionId,
    };

    final response = await ApiWrapper.post(
      '$_basePath/save-location/',
      body: payload,
      isauthenticated: true,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    }
    throw Exception(
        'Unable to ${save ? 'save' : 'unsave'} location (${response.statusCode}): ${response.body}');
  }
}
