import 'dart:convert';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/models/availibility.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/portfolio-images.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/settings/account_settings/blocked_model.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/template.dart';

class UserData {
  //get user data by id
  Future<UserModel> getUserData(int id) async {
    try {
      var response = await ApiWrapper.get('/user/$id/');
      if (response.statusCode != 200) {
        throw Exception(response.body);
      }
      var encoded = utf8.decode(response.bodyBytes);
      return UserModel.fromJson(encoded);
    } catch (e) {
      throw Exception(e);
    }
  }

  //get user portfolio by id
  Future<List<PortfolioImage>> getUserPortfolio(int id) async {
    try {
      var response = await ApiWrapper.get('/user/portfolio/$id/');
      if (response.statusCode != 200) {
        throw Exception(response.body);
      }
      final data = json.decode(utf8.decode(response.bodyBytes));
      List<PortfolioImage> p = [];
      for (var element in data) {
        p.add(PortfolioImage.fromMap(element));
      }
      return p;
    } catch (e) {
      throw Exception(e);
    }
  }

  //get user portfolio by id
  Future<List<BlockedModel>> getBlockedUsers() async {
    try {
      var response = await ApiWrapper.get(
        '/user/block/',
        isauthenticated: true,
      );
      List<BlockedModel> blocked = blockedModelFromJson(response.body);
      return blocked;
    } catch (e) {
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
    } catch (e) {
      throw Exception(e);
    }
  }

  // TODO: Not covered in integration_test
  Future<int> deleteUser(String password, String action) async {
    try {
      var response = await ApiWrapper.delete('/user/account/deletion/',
          isauthenticated: true,
          body: {"password": password, "action": action});

      return response.statusCode;
    } catch (e) {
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

  //bookmark user
  Future<int> bookmarkUser(int id) async {
    try {
      var response = await ApiWrapper.post('/user/bookmarks/',
          isauthenticated: true,
          body: {
            'bookmarked_user': id,
          });
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<BookmarkedUserModel>> getBookmarkImages() async {
    try {
      var response =
          await ApiWrapper.get('/files/my-bookmarks/', isauthenticated: true);

      List<BookmarkedUserModel> data = bookmarkedModelFromJson(response.body);
      return data;
    } catch (e) {
      throw Exception(e);
    }
  }

  //GET : /user/profile/checklist/
  Future<dynamic> getProfileChecklist() async {
    try {
      var response = await ApiWrapper.get('/user/profile/checklist/',
          isauthenticated: true);
      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      throw Exception(e);
    }
  }

  //GET : /user/profile/checklist/
  Future<List<Template>> getTemplates() async {
    try {
      var response =
          await ApiWrapper.get('/settings/report/', isauthenticated: true);
      List<Template> templateList = templateFromJson(response.body);

      return templateList;
    } catch (e) {
      throw Exception(e);
    }
  }

  ///user/availability/
  ///POST : /user/availability/
  ///
  /// TODO: Not covered in integration_test
  Future<int> setAvailability(SetAvailibityModel model) async {
    try {
      var response = await ApiWrapper.post('/user/availability/',
          isauthenticated: true, body: model.toMap());
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<String?> resetPassword(String otp, String newPassword) async {
    try {
      var response = await ApiWrapper.post('/user/reset/password/',
          isauthenticated: false, body: {'code': otp, 'password': newPassword});
      var decodedJson = json.decode(response.body);

      if (response.statusCode == 200) {
        return "success";
      } else if (decodedJson.containsKey('error')) {
        return decodedJson["error"];
      }
    } catch (e) {
      throw Exception(e);
    }
    return null;
  }
}
