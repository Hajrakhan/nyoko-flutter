import 'dart:convert';

import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/availibility.dart';
import 'package:nyoko/models/bookmark.dart';

class UserData {
  //get user data by id
  Future<dynamic> getUserData(int id) async {
    var response = await ApiWrapper.get('/user/$id/');
    return response.body;
  }

  //get user portfolio by id
  Future<dynamic> getUserPortfolio(int id) async {
    var response = await ApiWrapper.get('/user/portfolio/$id/');
    return response.body;
  }

  //bookmark user
  Future<int> bookmarkUser(int id) async {
    var response =
        await ApiWrapper.post('/user/bookmarks/', isauthenticated: true, body: {
      'bookmarked_user': id,
    });
    return response.statusCode;
  }

  Future<List<BookmarkedUserModel>> getBookmarkUser() async {
    var response =
        await ApiWrapper.get('/user/bookmarks/', isauthenticated: true);
    List<BookmarkedUserModel> data = [];
    var ddata = json.decode(response.body);
    if (response.statusCode == 200) {
      for (var i in ddata) {
        data.add(BookmarkedUserModel.fromMap(i['bookmarked_user']));
      }
    }
    return data;
  }

  //GET : /user/profile/checklist/
  Future<dynamic> getProfileChecklist() async {
    var response =
        await ApiWrapper.get('/user/profile/checklist/', isauthenticated: true);
    return json.decode(response.body);
  }

  ///user/availability/
  ///POST : /user/availability/
  ///
  Future<int> setAvailability(SetAvailibityModel model) async {
    var response = await ApiWrapper.post('/user/availability/',
        isauthenticated: true, body: model.toMap());
    return response.statusCode;
  }
}
