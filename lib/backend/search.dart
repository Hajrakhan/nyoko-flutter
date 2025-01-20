import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/src/response.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';
import 'package:nyoko/models/user.dart';

class SearchData {
  Future<List<SearchedUserModel>> searchUser(
    String search, {
    int? pageKey,
    int? pageSize,
  }) async {
    try {
      final String url =
          '/search/user?format=json&searchterm=$search${pageKey != null ? '&offset=$pageKey&limit=$pageSize' : '/'}';

      final response = await ApiWrapper.get(url, isauthenticated: false);
      print("search user $pageKey");
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        final List<int> savedUserIds = [];
        List<BookmarkedUserModel> bookmarkedusers =
            await UserData().getBookmarkUser();
        for (BookmarkedUserModel user in bookmarkedusers) {
          savedUserIds.add(user.bookmarkedUser!.id!);
        }

        return data.map((userData) {
          final searchedUser = SearchedUserModel.fromMap(userData);
          searchedUser.isBookmarked =
              savedUserIds.contains(searchedUser.photographer?.id);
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
      final response = await ApiWrapper.get(
          '/search/photographer/searched/$search?name=$search',
          isauthenticated: true);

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
      final response = await ApiWrapper.get(
          '/user/photographer/$id/?format=json',
          isauthenticated: true);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        //remove busy_hours
        PhotographerFullProfile profile = PhotographerFullProfile.fromMap(data);
        return profile;
      } else {
        return PhotographerFullProfile();
      }
    } catch (e) {
      rethrow;
    }
  }
}
