import 'dart:convert';

import 'package:localstorage/localstorage.dart';
import 'package:qap/Utils/functions/api.dart';
import 'package:qap/Utils/text_consts/message_texts.dart';
import 'package:qap/models/currency.dart';
import 'package:qap/models/dashboard-data.dart';
import 'package:qap/models/my-shoots.dart';
import 'package:qap/models/my-submissions.dart';
import 'package:qap/models/profile.dart';
import 'package:qap/models/updateemail.dart';
import 'package:qap/models/updatepassword.dart';
import 'dart:typed_data';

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
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<MySubmissionsModel> getMyMapUploads() async {
    try {
      final response = await ApiWrapper.get(
          "/files/map-location-image-submission/my-submissions/",
          isauthenticated: true);
      if (response.statusCode == 200) {
        MySubmissionsModel mySubmissions =
            MySubmissionsModel.fromJson(utf8.decode(response.bodyBytes));
        return mySubmissions;
      }
      throw Exception("Failed to get map uploads");
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<SubmissionsModel> getMapUploads(String id) async {
    try {
      final response = await ApiWrapper.get(
        "/files/map-location-image-submission/user/${id}",
      );
      if (response.statusCode == 200) {
        SubmissionsModel mySubmissions =
            SubmissionsModel.fromJson(utf8.decode(response.bodyBytes));
        return mySubmissions;
      }
      throw Exception("Failed to get map uploads");
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<MyShootsModel> getSharedWithMe() async {
    try {
      final response =
          await ApiWrapper.get("/files/shared-with-me/", isauthenticated: true);
      if (response.statusCode == 200) {
        MyShootsModel mySubmissions =
            MyShootsModel.fromJson(utf8.decode(response.bodyBytes));
        return mySubmissions;
      }
      throw Exception("Failed to get shared with me");
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<MyShootsModel> addShared(int deliverableid) async {
    try {
      final response = await ApiWrapper.post(
        "/files/add-shared/",
        body: {'deliverable_id': deliverableid},
        isauthenticated: true,
      );
      if (response.statusCode == 200) {
        MyShootsModel mySubmissions =
            MyShootsModel.fromJson(utf8.decode(response.bodyBytes));
        return mySubmissions;
      }
      throw Exception("Failed to get shared with me");
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<MyShootsModel> getMyShoots() async {
    try {
      final response = await ApiWrapper.get("/files/get-all-dilivries/",
          isauthenticated: true);
      if (response.statusCode == 200) {
        MyShootsModel mySubmissions =
            MyShootsModel.fromJson(utf8.decode(response.bodyBytes));
        return mySubmissions;
      }
      throw Exception("Failed to get map uploads");
    } catch (e) {
      throw Exception(e);
    }
  }

  //switch the profile
  static Future<String> switchProfile() async {
    try {
      var response =
          await ApiWrapper.post('/user/switch/role/', isauthenticated: true);

      if (storage.getItem('role') == 'photographer') {
        storage.setItem('role', 'user');
        return "user";
      } else {
        storage.setItem('role', 'photographer');
        return "photographer";
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<String> switchToUser() async {
    storage.setItem('role', 'user');
    print('role is: ');
    print(storage.getItem('role'));
    return "user";
  }

  //update the profile
  static Future<int> updateProfile(ProfileModel profile) async {
    try {
      final response = await ApiWrapper.put('/user/profile/',
          isauthenticated: true, body: profile.toMap());
      if (response.statusCode == 200) {
        return response.statusCode;
      } else {
        Map<String, dynamic> map = json.decode(response.body);
        if (map.containsKey('message')) {
          throw Exception(map['message']); // Server-specific error message
        } else if (map.containsKey('error')) {
          throw Exception(map['error']); // Server-specific error message
        } else {
          throw Exception(
              "An error occurred while updating your profile. Please check your details and try again.");
        }
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  //update the profile image
  static Future<int> updateProfileImage(String image) async {
    try {
      final response = await ApiWrapper.multipart('/user/profilepic/',
          isauthenticated: true, body: {'profile_photo': image});
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> updateProfileImageWeb(Uint8List imageBytes) async {
    try {
      final request = await ApiWrapper.uploadImageByUint8('/user/profilepic/',
          isauthenticated: true,
          imagesBytes: imageBytes,
          fieldName: 'profile_photo',
          imageName: 'image_${DateTime.now().millisecondsSinceEpoch}.png');
      String? m = await request.stream.bytesToString();
      return request.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> updateCoverImageWeb(Uint8List imageBytes) async {
    try {
      final request = await ApiWrapper.uploadImageByUint8('/user/cover/',
          isauthenticated: true,
          imagesBytes: imageBytes,
          imageName: 'image_${DateTime.now().millisecondsSinceEpoch}.png',
          fieldName: "cover_photo");
      return request.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  //update the cover_photo
  static Future<int> updateCoverPhoto(String image) async {
    try {
      final response = await ApiWrapper.multipart('/user/cover/',
          isauthenticated: true, body: {'cover_photo': image});
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  //set email
  static Future<String> setEmail(UpdateEmailModel email) async {
    try {
      final response = await ApiWrapper.post('/auth/users/set_email/',
          isauthenticated: true, body: email.toMap());

      if (response.statusCode == 204) {
        return "success";
      } else {
        var decodedJson = json.decode(response.body);

        if (decodedJson.containsKey('new_email')) {
          throw Exception(decodedJson['new_email']);
        } else if (decodedJson.containsKey('current_password')) {
          throw Exception("Incorrect password. Please try again");
        } else {
          throw Exception(
              "An error occurred while changing the email. Please try again.");
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<int> updatePublishUnpublish() async {
    try {
      final response = await ApiWrapper.post(
        '/user/account/publishing/',
        isauthenticated: true,
      );

      if (response.statusCode == 200) {
        return 200;
      } else {
        return response.statusCode;
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  //set password
  static Future<String> setPassword(UpdatePasswordModel password) async {
    try {
      final response = await ApiWrapper.post('/auth/users/set_password/',
          isauthenticated: true, body: password.toMap());

      if (response.statusCode == 204) {
        return "success";
      } else {
        var decodedJson = json.decode(response.body);

        if (decodedJson.containsKey('current_password')) {
          throw Exception("Incorrect current password. Please try again");
        } else if (decodedJson.containsKey('current_password')) {
          throw Exception("Incorrect current password. Please try again");
        } else if (decodedJson.containsKey("new_password")) {
          throw Exception(decodedJson["new_password"]);
        } else {
          throw Exception(
              "An error occurred while changing the password. Please check your password and try again.");
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<String> uploadIdCard(
    String nationalId,
  ) async {
    try {
      final response = await ApiWrapper.becomeaPhotographer('/user/add/idcard/',
          isauthenticated: true,
          body: {'id_card': nationalId, 'portfolio': null});
      if (response.statusCode == 200) {
        return "success";
      } else {
        String? m = await response.stream.bytesToString();

        Map map = json.decode(m);
        if (map.containsKey('error')) {
          return map["error"];
        } else {
          return "Try again";
        }
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<String> uploadIdCardWeb(
    Uint8List imagesBytes,
  ) async {
    try {
      final response = await ApiWrapper.uploadImageByUint8('/user/add/idcard/',
          isauthenticated: true,
          fieldName: "id_card",
          imageName: 'image_${DateTime.now().millisecondsSinceEpoch}.png',
          imagesBytes: imagesBytes);
      if (response.statusCode == 200) {
        return "success";
      } else {
        String? m = await response.stream.bytesToString();

        Map map = json.decode(m);
        if (map.containsKey('error')) {
          return map["error"];
        } else {
          return "Try again";
        }
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<String> uploadPortfoliopdf(
    String portfolio,
  ) async {
    try {
      final response = await ApiWrapper.becomeaPhotographer(
          '/user/add/pdfportfolio/',
          isauthenticated: true,
          body: {'id_card': null, 'pdf_portfolio': portfolio});
      if (response.statusCode == 200) {
        return "success";
      } else {
        String? m = await response.stream.bytesToString();
        print(m);

        Map map = json.decode(m);
        if (map.containsKey('error')) {
          return map["error"];
        } else {
          return "Try again";
        }
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> updatePortfolioWeb(Uint8List imageBytes) async {
    try {
      final request = await ApiWrapper.uploadImageByUint8(
          '/user/add/pdfportfolio/',
          isauthenticated: true,
          imagesBytes: imageBytes,
          imageName: 'image_${DateTime.now().millisecondsSinceEpoch}.pdf',
          fieldName: "pdf_portfolio");
      return request.statusCode;
    } catch (e) {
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
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<String> becomeAPhotographer() async {
    try {
      final response = await ApiWrapper.post('/user/request/approval/',
          isauthenticated: true);
      var decodedJson = json.decode(response.body);

      if (response.statusCode == 201) {
        return "success";
      } else if (decodedJson.containsKey('error')) {
        return decodedJson["error"];
      } else {
        return "Try again later";
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<String> profileSubmittedForApproval() async {
    try {
      final response = await ApiWrapper.get('/user/request/approval/',
          isauthenticated: true);
      var decodedJson = json.decode(response.body);

      if (response.statusCode == 200) {
        if (decodedJson.containsKey('approved')) {
          if (decodedJson['approved'] == true) {
            return 'approved';
          } else {
            return 'not approved';
          }
        } else {
          return "success";
        }
      } else if (decodedJson.containsKey('error')) {
        return decodedJson["error"];
      } else {
        return "Try again later";
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> updateCurrency(String code) async {
    try {
      print(code);
      final response = await ApiWrapper.post('/user/update/currency/',
          isauthenticated: true, body: {'currency': code});
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<DashbaordData?> getDashboardData() async {
    try {
      final response =
          await ApiWrapper.get('/user/dashboard/', isauthenticated: true);
      DashbaordData dashbaordData = dashbaordDataFromJson(response.body);
      return dashbaordData;
    } catch (e) {
      throw Exception(e);
    }
  }
}
