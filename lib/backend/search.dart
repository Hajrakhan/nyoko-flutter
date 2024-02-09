import 'dart:convert';

import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/file.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/searched.dart';
import 'package:nyoko/models/searchedUser.dart';
import 'package:nyoko/models/user.dart';

class SearchData {
  //search for photographers
  Future<List<SearchedModel>> searchPhotographers(String search,
      {String? date}) async {
    try {
      final response = await ApiWrapper.get('/search/$search/$date');
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        List<SearchedModel> searched = [];
        for (var i = 0; i < data.length; i++) {
          searched.add(SearchedModel.fromMap(data[i]));
        }
        return searched;
      } else {
        return [];
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  //get Explore photographers
  Future<List<SearchedModel>> getExplorePhotographers() async {
    try {
      final response = await ApiWrapper.get('/search/recomended');
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        List<SearchedModel> searched = [];
        for (var i = 0; i < data.length; i++) {
          searched.add(SearchedModel.fromMap(data[i]));
        }
        return searched;
      } else {
        return [];
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  //get featured images
  Future<List<FileModel>> getFeaturedImages() async {
    try {
      final response = await ApiWrapper.get('/search/featuredimages');
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        List<FileModel> featured = [];
        for (var i = 0; i < data.length; i++) {
          featured.add(FileModel.fromMap(data[i]));
        }
        return featured;
      } else {
        return [];
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  ///search/user/{searchterm}/{datetime}

  Future<List<SearchedUserModel>> searchUser(String search,
      {int? pageKey, int? pageSize, String? date}) async {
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
        List<SearchedUserModel> searched = [];
        for (var i = 0; i < data.length; i++) {
          searched.add(SearchedUserModel.fromMap(data[i]));
        }
        print(pageSize);
        print(pageKey);
        print('size of result+ ${searched.length}');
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
      final response =
          await ApiWrapper.get('/search/photographer/searched/$search');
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
