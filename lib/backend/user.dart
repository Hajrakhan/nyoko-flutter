import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/availibility.dart';
import 'package:nyoko/models/bookmark.dart';

class UserData {
  //get user data by id
  Future<dynamic> getUserData(int id) async {
    try {
      var response = await ApiWrapper.get('/user/$id/');
      return utf8.decode(response.bodyBytes);
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //get user portfolio by id
  Future<dynamic> getUserPortfolio(int id) async {
    try {
      var response = await ApiWrapper.get('/user/portfolio/$id/');
      return utf8.decode(response.bodyBytes);
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //bookmark user
  Future<int> bookmarkUser(int id) async {
    try {
      var response = await ApiWrapper.post('/user/bookmarks/',
          isauthenticated: true,
          body: {
            'bookmarked_user': id,
          });
      return response.statusCode;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  Future<List<BookmarkedUserModel>> getBookmarkUser() async {
    try {
      var response =
          await ApiWrapper.get('/user/bookmarks/', isauthenticated: true);
      List<BookmarkedUserModel> data = [];
      var ddata = json.decode(utf8.decode(response.bodyBytes));
      if (response.statusCode == 200) {
        for (var i in ddata) {
          data.add(BookmarkedUserModel.fromMap(i['bookmarked_user']));
        }
      }
      return data;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //GET : /user/profile/checklist/
  Future<dynamic> getProfileChecklist() async {
    try {
      var response = await ApiWrapper.get('/user/profile/checklist/',
          isauthenticated: true);
      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e, s) {
      throw Exception(e);
    }
  }

  ///user/availability/
  ///POST : /user/availability/
  ///
  Future<int> setAvailability(SetAvailibityModel model) async {
    try {
      var response = await ApiWrapper.post('/user/availability/',
          isauthenticated: true, body: model.toMap());
      debugPrint(response.body.toString());
      return response.statusCode;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //post /user/reset/password/
  Future<int> resetPassword(String otp, String newPassword) async {
    try {
      var response = await ApiWrapper.post('/user/reset/password/',
          isauthenticated: false, body: {'code': otp, 'password': newPassword});

      print(response.body.toString());
      return response.statusCode;
    } catch (e, s) {
      throw Exception(e);
    }
  }
}
