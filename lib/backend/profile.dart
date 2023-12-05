import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/currency.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/models/updatepassword.dart';

class Profile {
  static final LocalStorage storage = LocalStorage('nyoko');
  static ProfileModel? profile;
  static Future<ProfileModel> getProfile() async {
    try {
      final response =
          await ApiWrapper.get('/user/profile/', isauthenticated: true);
      if (response.statusCode == 200) {
        profile = ProfileModel.fromJson(utf8.decode(response.bodyBytes));
        return profile!;
      }
      return profile!;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //switch the profile
  static Future<void> switchProfile() async {
    try {
      await ApiWrapper.post('/user/switch/role/', isauthenticated: true);
      print('storage role is ' + storage.getItem('role'));
      if (storage.getItem('role') == 'photographer') {
        storage.setItem('role', 'user');
      } else {
        storage.setItem('role', 'photographer');
      }
      print('updated storage role is ' + storage.getItem('role'));
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //update the profile
  static Future<int> updateProfile(ProfileModel profile) async {
    try {
      final response = await ApiWrapper.put('/user/profile/',
          isauthenticated: true, body: profile.toMap());
      return response.statusCode;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //update the profile image
  static Future<int> updateProfileImage(String image) async {
    try {
      final response = await ApiWrapper.multipart('/user/profilepic/',
          isauthenticated: true, body: {'profile_photo': image});
      return response.statusCode;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //update the cover_photo
  static Future<int> updateCoverPhoto(String image) async {
    try {
      final response = await ApiWrapper.multipart('/user/cover/',
          isauthenticated: true, body: {'cover_photo': image});
      return response.statusCode;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //set email
  static Future<int> setEmail(UpdateEmailModel email) async {
    try {
      final response = await ApiWrapper.post('/auth/users/set_email/',
          isauthenticated: true, body: email.toMap());
      return response.statusCode;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //set password
  static Future<int> setPassword(UpdatePasswordModel password) async {
    try {
      final response = await ApiWrapper.post('/auth/users/set_password/',
          isauthenticated: true, body: password.toMap());
      return response.statusCode;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //become a photographer
  static Future<int> becomePhotographer(
      String nationalId, String policeClearance, String portfolio) async {
    try {
      final response = await ApiWrapper.becomeaPhotographer(
          '/user/request/approval/',
          isauthenticated: true,
          body: {
            'nationalIdCard': nationalId,
            'policeClearance': policeClearance,
            'portfolio': portfolio
          });

      debugPrint(response.statusCode.toString());
      return response.statusCode;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //completion status of the photographer
  ///user/profile/completed
  /// return int
  static Future<int> completionStatus() async {
    try {
      final response = await ApiWrapper.get('/user/profile/completed/',
          isauthenticated: true);
      if (response.statusCode == 200) {
        var body = json.decode(utf8.decode(response.bodyBytes));
        return body['profile_completion_percentage'];
      }
      return 0;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  ///user/update/currency/
  ///Get the currency
  ///
  static Future<List<CurrencyModel>> getCurrency() async {
    try {
      final response =
          await ApiWrapper.get('/user/update/currency/', isauthenticated: true);
      if (response.statusCode == 200) {
        var dataDecoded = json.decode(utf8.decode(response.bodyBytes));
        final List<CurrencyModel> data = [];
        for (var item in dataDecoded) {
          data.add(CurrencyModel.fromMap(item));
        }
        return data;
      }
      return [];
    } catch (e, s) {
      throw Exception(e);
    }
  }

  ///user/update/currency/
  ///Update Currency take Code

  static Future<int> updateCurrency(String code) async {
    try {
      print(code);
      final response = await ApiWrapper.post('/user/update/currency/',
          isauthenticated: true, body: {'currency': code});
      return response.statusCode;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //user/update/username/
  //Update Username
  static Future updateUsername(String username, String password) async {
    try {
      final response = await ApiWrapper.post('/user/update/username/',
          isauthenticated: true,
          body: {'username': username, 'password': password});
      return {
        'status': response.statusCode,
        'message': response.body.toString()
      };
    } catch (e, s) {
      throw Exception(e);
    }
  }
}
