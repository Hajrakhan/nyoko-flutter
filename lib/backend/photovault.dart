import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/models/deliverable.dart';
import 'package:nyoko/models/dropboxFile.dart';
import 'package:nyoko/models/publicportfolio.dart';
import 'package:nyoko/splash/auth_controller.dart';

class PhotovaultBackend {
  //make dilivery folder
  //Takes in the booking id
  Future<int> makeDeliveryFolder(int bookingId) async {
    try {
      final response = await ApiWrapper.post('/files/make-new-dilivry-folder/',
          body: {'booking_id': bookingId}, isauthenticated: true);
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> deleteFile(int diliverableId, int? fileId) async {
    try {
      var response = await ApiWrapper.delete(
        '/files/delete-single-file-from-dropbox/?diliverable_id=$diliverableId&file_id=$fileId',
        isauthenticated: true,
      );
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  //get all pictures for a booking
  //get request
  //takes in the booking id
  Future<List<DropboxFileModel>> getPictures(int bookingId,
      {String? token}) async {
    try {
      final response = await ApiWrapper.get(
          '/files/get-files-from-dropbox/?booking_id=$bookingId',
          isauthenticated: true,
          token1: token);
      if (response.statusCode == 200) {
        //from the files node in the json returnlist of Strings
        final data = json.decode(utf8.decode(response.bodyBytes));

        List<DropboxFileModel> dropboxFiles = [];
        for (var i = 0; i < data.length; i++) {
          DropboxFileModel file = DropboxFileModel.fromMap(data[i]);
          dropboxFiles.add(file);
        }
        return dropboxFiles;
      } else {
        return [];
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  //get all folders for user
  //takes no arguments
  Future<List<DeliverableModel>> getFolders() async {
    try {
      final response = await ApiWrapper.get('/files/get-all-dilivries/',
          isauthenticated: true);
      if (response.statusCode == 200) {
        //from the files node in the json returnlist of Strings
        final data = json.decode(utf8.decode(response.bodyBytes));
        var folders = data['dilerables'];
        List<DeliverableModel> deliverables = [];

        for (var i = 0; i < folders.length; i++) {
          if (folders[i]['booking']['bookingItem_id'] == null) {
            continue;
          }

          DeliverableModel folder = DeliverableModel.fromMap(folders[i]);
          deliverables.add(folder);
        }
        return deliverables;
      } else {
        return [];
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<DeliverableModel?> getFolder(bookingId) async {
    try {
      final response = await ApiWrapper.get('/files/get-dilivry/$bookingId/',
          isauthenticated: false);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));

        DeliverableModel folder = DeliverableModel.fromMap(data["dilerable"]);
        return folder;
      } else {}
    } catch (e) {
      throw Exception(e);
    }
    return null;
  }

  //{{BASE_URL}}/files/upload-file-to-dropbox/
  //upload file to dropbox
  //takes in the booking id and the file
  Future<int> uploadFileToDropbox(int bookingId, String file) async {
    try {
      final response = await ApiWrapper.uploadDropbox(
          '/files/upload-file-to-dropbox/',
          body: {'booking_id': bookingId.toString(), 'files': file},
          isauthenticated: true);
      debugPrint(response.statusCode.toString());
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<int> uploadFileToDropboxFromWeb(int bookingId, Uint8List file) async {
    try {
      final response = await ApiWrapper.uploadImageByUint8(
          '/files/upload-file-to-dropbox/',
          isauthenticated: true,
          body: {'booking_id': bookingId.toString()},
          imagesBytes: file!,
          fieldName: 'files',
          imageName: 'image_${DateTime.now().millisecondsSinceEpoch}.png');
      debugPrint(response.reasonPhrase.toString());

      debugPrint(response.statusCode.toString());
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  //{{BASE_URL}}/files/download-files/?booking_id=6
  //download files
  //takes in the booking id
  Future<String> downloadFilesUrl(int bookingId) async {
    try {
      final response = await ApiWrapper.get(
          '/files/download-files/?booking_id=$bookingId',
          isauthenticated: true);
      if (response.statusCode == 200) {
        //from the files node in the json returnlist of Strings
        final data = json.decode(utf8.decode(response.bodyBytes));
        return data['url'] ?? '';
      } else {
        return '';
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  /// Fetch public portfolio images (paginated)
  /// [category] is the category name (optional)
  /// [page] is the page number (optional)
  /// [token] is the auth token (optional, for authenticated requests)
  Future<PublicPortfolioPaginatedResponse?> getPublicPortfolioImages({
    String? category,
    int? page,
  }) async {
    try {
      String url = '/files/images?';
      if (category != null && category.isNotEmpty) {
        url += 'category=${Uri.encodeComponent(category)}&';
      }
      if (page != null) {
        url += 'page=$page&';
      }
      // Remove trailing & or ?
      if (url.endsWith('&') || url.endsWith('?')) {
        url = url.substring(0, url.length - 1);
      }
      bool isLoggedin = Get.find<AuthController>().isUserLoggedIn;
      final response = await ApiWrapper.get(
        url,
        isauthenticated: isLoggedin,
      );
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return PublicPortfolioPaginatedResponse.fromJson(data);
      } else {
        return null;
      }
    } catch (e) {
      debugPrint('Error fetching public portfolio images: $e');
      return null;
    }
  }

  //bookmark picture toogle api /files/bookmark-picture/
  Future<int> bookmarkPicture(int fileId) async {
    try {
      final response = await ApiWrapper.post('/files/bookmark-picture/',
          body: {'file_id': fileId}, isauthenticated: true);
      print(response.statusCode);
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }
}
