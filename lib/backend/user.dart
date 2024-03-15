import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/availibility.dart';
import 'package:nyoko/models/blocked.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/template.dart';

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

  //get user portfolio by id
  Future<dynamic> getBlockedUsers() async {
    try {
      var response = await ApiWrapper.get(
        '/user/block/',
        isauthenticated: true,
      );
      List<BlockedModel> blocked = blockedModelFromJson(response.body);
      return blocked;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //bookmark user
  Future<int> blockUser(int id) async {
    try {
      var response =
          await ApiWrapper.post('/user/block/', isauthenticated: true, body: {
        "blocked_user": id,
      });
      return response.statusCode;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  Future<int> deleteUser(String password, String action) async {
    try {
      var response = await ApiWrapper.delete('/user/account/deletion/',
          isauthenticated: true,
          body: {"password": password, "action": action});
      return response.statusCode;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  Future<int> reportUser(
      {String? title,
      int? againstUser,
      String? detail,
      int? templateId}) async {
    try {
      var response = await ApiWrapper.post('/settings/report/complaints/',
          isauthenticated: true,
          body: {
            "title": title,
            "against_user": againstUser,
            "details": "profile",
            "other": detail == "" ? title : detail,
            "template_id": templateId
          });
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<int> unblockUser(int id) async {
    try {
      var response = await ApiWrapper.delete(
        '/user/block/?blocked_user=$id',
        isauthenticated: true,
      );
      return response.statusCode;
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

      List<BookmarkedUserModel> data = bookmarkedModelFromJson(response.body);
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

  //GET : /user/profile/checklist/
  Future<List<Template>> getTemplates() async {
    try {
      var response =
          await ApiWrapper.get('/settings/report/', isauthenticated: true);
      print(response.body);
      List<Template> templateList = templateFromJson(response.body);

      return templateList;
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
