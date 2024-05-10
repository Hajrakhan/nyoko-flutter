import 'dart:convert';

import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/file.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/searched.dart';
import 'package:nyoko/search_screen/models/searchedUser.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/providers/search.dart';

class SearchData {
  Future<List<SearchedUserModel>> searchUser(
    String search, {
    int? pageKey,
    int? pageSize,
  }) async {
    try {
      final response;
      if (pageKey != null) {
        response = await ApiWrapper.get(
            '/search/user?format=json&searchterm=$search&offset=$pageKey&limit=$pageSize',
            isauthenticated: true);
      } else {
        response = await ApiWrapper.get(
            '/search/user?format=json&searchterm=$search/',
            isauthenticated: true);
      }
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        List<BookmarkedUserModel> bookmarkedUsers =
            await UserData().getBookmarkUser();
        List<int> savedUsers =
            bookmarkedUsers.map((user) => user.bookmarkedUser!.id!).toList();
        List<SearchedUserModel> searched = [];
        for (var userData in data) {
          try {
            SearchedUserModel searchedUser =
                SearchedUserModel.fromMap(userData);
            searchedUser.isBookmarked =
                savedUsers.contains(searchedUser.photographer!.id);
            searched.add(searchedUser);
          } catch (e) {
            print('Error parsing searched user data: $e');
            // Handle the error or skip the problematic data
          }
        }
        return searched;
      } else {
        return [];
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  ///search/photographer/searched/alif
  /// search/photographer/searched/{searchterm}

  Future<List<UserModel>> searchPhotographerUsername(String search) async {
    try {
      final response = await ApiWrapper.get(
          '/search/photographer/searched/$search?name=$search',
          isauthenticated: true);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        List<UserModel> searched = [];
        for (var i = 0; i < data.length; i++) {
          searched.add(UserModel.fromMap(data[i]));
        }
        return searched;
      } else {
        print(response.statusCode);
        return [];
      }
    } catch (e) {
      throw Exception(e);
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
