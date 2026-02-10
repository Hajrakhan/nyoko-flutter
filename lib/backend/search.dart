import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/splash/auth_controller.dart';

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
}
