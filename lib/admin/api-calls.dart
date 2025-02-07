import 'dart:convert';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/admin/model.dart';

class AdminApis {
  Future<AprovalRequests> getAProvalRequests(
      // int? pageKey,
      // int? pageSize,
      ) async {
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
}
