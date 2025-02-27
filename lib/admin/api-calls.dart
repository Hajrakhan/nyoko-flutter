import 'dart:convert';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/admin/models/model.dart';
import 'package:nyoko/admin/models/user.dart';
import 'package:nyoko/models/photogapherProfile.dart';

class AdminApis {
  Future<AprovalRequests> getAProvalRequests() async {
    try {
      String url = '/staff/photographer/approval-requests/';
      final response = await ApiWrapper.get(url, isauthenticated: true);
      if (response.statusCode == 200) {
        AprovalRequests aprovalRequests = aprovalRequestFromJson(response.body);
        aprovalRequests.results =
            aprovalRequests.results!.where((e) => e.approved != true).toList();

        return aprovalRequests;
      } else {
        throw Exception('Failed to load data');
      }
    } catch (e) {
      throw Exception("Failed to load photographers");
    }
  }

  Future<AdminUsers> getUsers(
      {int? limit,
      int? offset,
      String? search,
      bool? isPhotographer,
      bool? isActive}) async {
    try {
      String url = '/staff/users/?';
      if (limit != null) {
        url += 'limit=$limit';
      }
      if (offset != null) {
        url += '&offset=$offset';
      }
      if (search != null) {
        url += '&search=$search';
      }
      if (isPhotographer != null) {
        url += '&is_photographer=${isPhotographer}';
      }
      if (isActive != null) {
        url += '&is_active=$isActive';
      }
      print(url);
      final response = await ApiWrapper.get(url, isauthenticated: true);
      if (response.statusCode == 200) {
        AdminUsers adminUsers = adminUsersFromJson(response.body);

        return adminUsers;
      } else {
        throw Exception('Failed to load data');
      }
    } catch (e) {
      throw Exception("Failed to load photographers");
    }
  }

  Future<PhotographerFullProfile> getPhotographerProfileById(int id) async {
    try {
      final response = await ApiWrapper.get('/staff/photographer/$id/',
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

  Future<PhotographerFullProfile> fetchPhotographerDataById(int id) async {
    try {
      final response =
          await ApiWrapper.get('/staff/users/$id/', isauthenticated: true);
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

  Future<int> approvePhotographer(int id) async {
    try {
      var response = await ApiWrapper.post('/staff/photographer/approve/',
          isauthenticated: true,
          body: {
            "photographer_id": id,
          });
      if (response.statusCode == 200) {
        return response.statusCode;
      } else {
        String responseBody = response.body;
        Map<String, dynamic> map = json.decode(responseBody);
        if (map.containsKey('error')) {
          throw Exception(map['error']); // Server-specific error message
        } else if (map.containsKey('error')) {
          throw Exception(map['error']); // Server-specific error message
        } else {
          throw Exception(
              "An error occurred while approving the photographer. Please try again.");
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<int> rejectPhotographer(int id) async {
    try {
      var response = await ApiWrapper.post('/staff/photographer/reject/',
          isauthenticated: true,
          body: {
            "photographer_id": id,
          });
      if (response.statusCode == 200) {
        return response.statusCode;
      } else {
        String responseBody = response.body;
        Map<String, dynamic> map = json.decode(responseBody);
        if (map.containsKey('error')) {
          throw Exception(map['error']); // Server-specific error message
        } else if (map.containsKey('error')) {
          throw Exception(map['error']); // Server-specific error message
        } else {
          throw Exception(
              "An error occurred while approving the photographer. Please try again.");
        }
      }
    } catch (e) {
      rethrow;
    }
  }
}
