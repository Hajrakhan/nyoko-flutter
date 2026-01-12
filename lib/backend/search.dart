import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:qap/Utils/consts/env_file.dart';
import 'package:qap/Utils/functions/api.dart';
import 'package:qap/not-used-screen/homescreen/models/map-location-category.dart';
import 'package:qap/models/photogapherProfile.dart';
import 'package:qap/not-used-screen/homescreen/models/searchedUser.dart';
import 'package:qap/models/user.dart';
import 'package:qap/models/visited_location.dart';
import 'package:qap/splash/auth_controller.dart';
import 'package:qap/not-used-screen/homescreen/models/mapLocation.dart';

import 'package:qap/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:qap/Utils/functions/random.dart' as js;

class SearchData {
  Future<List<SearchedUserModel>> searchUser(
    String search, {
    int? pageKey,
    int? pageSize,
    String? categoryId,
  }) async {
    try {
      final String url =
          '/search/user?format=json&searchterm=$search${pageKey != null ? '&offset=$pageKey&limit=$pageSize' : ''}${categoryId != null ? '&category=$categoryId' : ''}';
      bool isLoggedin = Get.find<AuthController>().isUserLoggedIn;
      final response = await ApiWrapper.get(url, isauthenticated: isLoggedin);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));

        return data.map((userData) {
          final searchedUser = SearchedUserModel.fromMap(userData);
          return searchedUser;
        }).toList();
      }

      return [];
    } catch (e) {
      debugPrint('Error searching users: $e');
      return [];
    }
  }

  Future<List<MapLocationCategory>> getAllLocationCategories() async {
    try {
      final response = await ApiWrapper.get('/files/map-location-categories/',
          isauthenticated: false);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((e) => MapLocationCategory.fromJson(e)).toList();
      } else {
        debugPrint('Failed to fetch all locations: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      debugPrint('Error fetching all locations: $e');
      return [];
    }
  }

  Future<List<UserModel>> searchPhotographerUsername(String search) async {
    try {
      bool isLoggedin = Get.find<AuthController>().isLoggedIn.value;
      final response = await ApiWrapper.get(
          '/search/photographer/searched/$search?name=$search',
          isauthenticated: isLoggedin);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((user) => UserModel.fromMap(user)).toList();
      }

      debugPrint(
          'Photographer search failed with status: ${response.statusCode}');
      return [];
    } catch (e) {
      debugPrint('Error searching photographers: $e');
      return [];
    }
  }

  ///user/photographer/2/?format=json
  ///user/photographer/{id}/?format=json
  ///get photographer by id
  ///return PhotographerFullProfile
  Future<PhotographerFullProfile> getPhotographerProfileById(int id) async {
    try {
      bool isLoggedIN = Get.find<AuthController>().isLoggedIn.value;
      final response = await ApiWrapper.get(
          '/user/photographer/$id/?format=json',
          isauthenticated: isLoggedIN);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        //remove busy_hours

        PhotographerFullProfile profile = PhotographerFullProfile.fromMap(data);
        js.WebFunctions().updateMetaTags(
            '${profile.firstName} ${profile.lastName}',
            profile.about ?? '',
            profile.profilePhoto ?? '');
        return profile;
      } else {
        return PhotographerFullProfile();
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Get a single location by slug
  Future<ExploreLocation?> getLocationBySlug(
      String slug, String google_places_id) async {
    try {
      final response = await ApiWrapper.get(
          '/files/map-locations/$slug/?google_places_id=${google_places_id}',
          isauthenticated:
              Get.find<AuthController>().isLoggedIn.value ? true : false);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        LocationResponse locationResponse = LocationResponse.fromJson(data);
        return locationResponse.location;
      } else {
        debugPrint('Failed to fetch location by slug: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Error fetching location by slug: $e');
      return null;
    }
  }

  /// Get nearby locations by id
  Future<List<ExploreLocation>> getNearbyLocations(
      {String? id, double? latitude, double? longitude}) async {
    try {
      String url = '/files/map-locations/nearby/';
      if (id != null && id.isNotEmpty) {
        url += '?id=$id';
      }
      if (latitude != null && longitude != null) {
        url += '?latitude=$latitude&longitude=$longitude';
      }
      final response = await ApiWrapper.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((e) => ExploreLocation.fromJson(e)).toList();
      } else {
        debugPrint('Failed to fetch nearby locations: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      debugPrint('Error fetching nearby locations: $e');
      return [];
    }
  }

  /// Get all locations
  Future<List<ExploreLocation>> getAllLocations(String search,
      {String? categoryId,
      String? mood,
      String? demographic,
      String? type,
      String? budget,
      String? time,
      String? timeOfTheDay,
      String? googlePlaceId,
      int? radius,
      double? latitude,
      double? longitude}) async {
    try {
      String url = '/files/map-locations/';
      List<String> params = [];

      if (search.isNotEmpty) {
        params.add('search=$search');
      }
      if (categoryId != null && categoryId.isNotEmpty) {
        params.add('category_id=$categoryId');
      }
      if (mood != null && mood.isNotEmpty) {
        params.add('tags=${mood.toLowerCase()}');
      }
      if (demographic != null && demographic.isNotEmpty) {
        params.add('demographic=${demographic.toLowerCase()}');
      }
      if (type != null && type.isNotEmpty) {
        params.add('type=${type.toLowerCase()}');
      }
      if (budget != null && budget.isNotEmpty) {
        params.add('budget=${budget.toLowerCase()}');
      }
      if (time != null && time.isNotEmpty) {
        params.add('time=${time.toLowerCase()}');
      }
      if (timeOfTheDay != null && timeOfTheDay.isNotEmpty) {
        params.add('time_of_day=${timeOfTheDay.toLowerCase()}');
      }
      if (googlePlaceId != null && googlePlaceId.isNotEmpty) {
        params.add('google_places_id=${googlePlaceId}');
      }
      if (latitude != null) {
        params.add('latitude=$latitude');
      }
      if (longitude != null) {
        params.add('longitude=$longitude');
      }
      if (radius != null) {
        params.add('radius=$radius');
      }
      if (params.isNotEmpty) {
        url += '?${params.join('&')}';
      }

      print("url: $url");
      final response = await ApiWrapper.get(url,
          isauthenticated:
              Get.find<AuthController>().isLoggedIn.value ? true : false);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        print("data: ${data.length}");
        return data.map((e) => ExploreLocation.fromJson(e)).toList();
      } else {
        debugPrint('Failed to fetch all locations: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      debugPrint('Error fetching all locations: $e');
      return [];
    }
  }

  /// Get all locations
  Future<List<ExploreLocation>> getAllLocationsGoogle(
    String search, {
    String? item,
  }) async {
    try {
      String url = '/files/map-locations/';
      List<String> params = [];

      if (search.isNotEmpty) {
        params.add('search=$search');
      }

      if (params.isNotEmpty) {
        url += '?${params.join('&')}';
      }

      final response = await ApiWrapper.get(url,
          isauthenticated:
              Get.find<AuthController>().isLoggedIn.value ? true : false);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((e) => ExploreLocation.fromJson(e)).toList();
      } else {
        debugPrint('Failed to fetch all locations: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      debugPrint('Error fetching all locations: $e');
      return [];
    }
  }

  Future<RecommendedLocation?> getRecomendedLocations({int? limit}) async {
    try {
      String url = '/files/recommended-locations/?$limit';
      final response = await ApiWrapper.get(url, isauthenticated: true);

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return RecommendedLocation.fromJson(data);
      } else {
        debugPrint('Failed to fetch all locations: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Error fetching all locations: $e');
      return null;
    }
  }

  Future<List<ExploreLocation>?> getLikedLocations({int? limit}) async {
    try {
      String url = '/files/map-locations/like';
      final response = await ApiWrapper.get(url, isauthenticated: true);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((e) => ExploreLocation.fromJson(e)).toList();
      } else {
        debugPrint('Failed to fetch all locations: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Error fetching all locations: $e');
      return null;
    }
  }

  /// Like a location by map_location_id
  Future<bool> likeLocation(String mapLocationId) async {
    try {
      final response = await ApiWrapper.post('/files/map-locations/like',
          body: {'map_location_id': mapLocationId}, isauthenticated: true);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        debugPrint('Failed to like location: \\${response.statusCode}');
        return false;
      }
    } catch (e) {
      debugPrint('Error liking location: \\${e.toString()}');
      return false;
    }
  }

  Future<bool> markLocationVisited(String locationId) async {
    try {
      final response = await ApiWrapper.post(
        '/files/locations/$locationId/visited/',
        body: const {},
        isauthenticated: true,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        debugPrint('Failed to mark location visited: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      debugPrint('Error marking location visited: $e');
      return false;
    }
  }

  Future<List<VisitedLocation>?> getVisitedLocations() async {
    try {
      final response = await ApiWrapper.get(
        '/files/locations/visited/?',
        isauthenticated: true,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        return data.map((e) => VisitedLocation.fromJson(e)).toList();
      } else {
        debugPrint('Failed to fetch visited locations: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Error fetching visited locations: $e');
      return null;
    }
  }

  Future<bool> removeVisitedLocation(int visitedLocationId) async {
    try {
      String url = '/files/locations/$visitedLocationId/visited/';
      print(url);
      final response = await ApiWrapper.delete(
        url,
        isauthenticated: true,
      );
      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        debugPrint('Failed to remove visited location: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      debugPrint('Error removing visited location: $e');
      return false;
    }
  }

  Future<double?> getDistanceInMeters({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
  }) async {
    try {
      final apiKey = envConsts().GOOGLE_MAP_API_KEY2;
      final url =
          'https://maps.googleapis.com/maps/api/distancematrix/json?units=metric&origins=$originLat,$originLng&destinations=$destinationLat,$destinationLng&key=$apiKey';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) {
        debugPrint(
            'Distance Matrix request failed: ${response.statusCode} ${response.reasonPhrase}');
        return null;
      }
      final data = json.decode(response.body);
      if (data['status'] != 'OK') {
        debugPrint('Distance Matrix API error: ${data['status']}');
        return null;
      }
      final rows = data['rows'] as List<dynamic>?;
      if (rows == null ||
          rows.isEmpty ||
          rows.first['elements'] == null ||
          (rows.first['elements'] as List).isEmpty) {
        return null;
      }
      final element = rows.first['elements'].first;
      if (element['status'] != 'OK') {
        debugPrint(
            'Distance Matrix element error: ${element['status'] ?? 'unknown'}');
        return null;
      }
      final distance = element['distance'];
      if (distance == null) {
        return null;
      }
      final value = distance['value'];
      if (value is num) {
        return value.toDouble();
      }
      return double.tryParse(value.toString());
    } catch (e) {
      debugPrint('Error fetching distance from Google: $e');
      return null;
    }
  }

  /// Fetch nearby places using Google Places API when local data is empty
  Future<List<ExploreLocation>> searchPlacesFromGoogle({String? search}) async {
    try {
      final apiKey = envConsts().GOOGLE_MAP_API_KEY;
      final url =
          'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$search&key=${apiKey}&language=en&components=country:qa';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Origin': 'http://localhost',
          'X-Requested-With': 'XMLHttpRequest',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK' && data['predictions'] != null) {
          List<dynamic> places = data['predictions'];
          places = places.length > 10 ? places.sublist(0, 10) : places;

          return places.map((place) {
            return ExploreLocation(
              id: place['place_id'] ??
                  DateTime.now().millisecondsSinceEpoch.toString(),
              slug: place['place_id'] ??
                  DateTime.now().millisecondsSinceEpoch.toString(),
              name: place['structured_formatting']?["main_text"] ??
                  'Unknown Place',
              description:
                  place['description'] ?? place['formatted_address'] ?? '',
              address: place['structured_formatting']["secondary_text"] ??
                  place['formatted_address'] ??
                  '',
              latitude: 0.0,
              longitude: 0.0,
              isFeatured: false,
              images: [],
              googlePlacesId: place['place_id'],
              isGooglePlace: true,
              saved: false,
            );
          }).toList();
        } else {
          debugPrint('Google Places API error: ${data['status']}');
          return [];
        }
      } else {
        debugPrint('Failed to fetch nearby places: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      debugPrint('Error fetching nearby places from Google: $e');
      return [];
    }
  }
}
