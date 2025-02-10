import 'dart:convert';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/admin/model.dart';
import 'package:nyoko/models/photogapherProfile.dart';

class AdminApis {
  Future<AprovalRequests> getAProvalRequests() async {
    try {
      String url = '/staff/photographer/approval-requests/';
      final response = await ApiWrapper.get(url, isauthenticated: true);
      if (response.statusCode == 200) {
        AprovalRequests aprovalRequests = aprovalRequestFromJson(response.body);
        return aprovalRequests;
      } else {
        throw Exception('Failed to load data');
      }
    } catch (e) {
      throw Exception("Failed to load photographers");
    }
  }

  Future<PhotographerFullProfile> getPhotographerProfileById(int id) async {
    try {
      final response = await ApiWrapper.get('/staff/photographer/$id',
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
