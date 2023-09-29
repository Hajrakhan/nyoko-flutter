import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/models/dropboxFile.dart';
import 'package:nyoko/Utils/api.dart';

class PhotovaultBackend {
  //make dilivery folder
  //Takes in the booking id
  Future<int> makeDeliveryFolder(int bookingId) async {
    final response = await ApiWrapper.post('/files/make-new-dilivry-folder/',
        body: {'booking_id': bookingId}, isauthenticated: true);
    return response.statusCode;
  }

  //upload picture
  //takes the files as a single picture
  Future<int> uploadPicture(int bookingId, String file) async {
    final response = await ApiWrapper.post('/files/upload/',
        body: {'booking_id': bookingId, 'file': file}, isauthenticated: true);
    return response.statusCode;
  }

  //get all pictures for a booking
  //get request
  //takes in the booking id
  Future<List<DropboxFileModel>> getPictures(int bookingId) async {
    final response = await ApiWrapper.get(
        '/files/get-files-from-dropbox/?booking_id=$bookingId',
        isauthenticated: true);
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
  }

  //get all folders for user
  //takes no arguments
  Future<List<DeliverableModel>> getFolders() async {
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
  }

  //{{BASE_URL}}/files/upload-file-to-dropbox/
  //upload file to dropbox
  //takes in the booking id and the file
  Future<int> uploadFileToDropbox(int bookingId, String file) async {
    final response = await ApiWrapper.uploadDropbox(
        '/files/upload-file-to-dropbox/',
        body: {'booking_id': bookingId.toString(), 'files': file},
        isauthenticated: true);
    debugPrint(response.statusCode.toString());
    return response.statusCode;
  }

  //{{BASE_URL}}/files/download-files/?booking_id=6
  //download files
  //takes in the booking id
  Future<String> downloadFilesUrl(int bookingId) async {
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
  }
}
