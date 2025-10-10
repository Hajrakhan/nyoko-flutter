import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/not-used-screen/homescreen/models/map-location-category.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/not-used-screen/homescreen/models/searchedUser.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/not-used-screen/homescreen/models/mapLocation.dart';

import 'package:nyoko/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/random.dart' as js;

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
  Future<ExploreLocation?> getLocationBySlug(String slug) async {
    try {
      final response = await ApiWrapper.get('/files/map-locations/$slug/',
          isauthenticated:
              Get.find<AuthController>().isLoggedIn.value ? true : false);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return ExploreLocation.fromJson(data);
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
  Future<List<ExploreLocation>> getNearbyLocations(String id) async {
    try {
      final response = await ApiWrapper.get('/files/map-locations/$id/nearby/');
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
      {String? categoryId, String? mood}) async {
    try {
      String url = '/files/map-locations/';
      List<String> params = [];

      if (search.isNotEmpty) {
        params.add('search=$search');
      }
      if (categoryId != "") {
        params.add('category_id=$categoryId');
      }
      if (mood != null && mood.isNotEmpty) {
        params.add('tags=${mood.toLowerCase()}');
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
}
