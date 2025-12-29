import 'dart:convert';

import 'package:qap/Utils/functions/api.dart';
import 'package:qap/models/location.dart';

class LocationData {
  //get all locations
  Future<LocationsModel> addLocation(LocationsModel location) async {
    try {
      final response = await ApiWrapper.post('/booking/location/',
          isauthenticated: true, body: location.toMap());
      if (response.statusCode == 201) {
        return LocationsModel.fromMap(
            json.decode(utf8.decode(response.bodyBytes)));
      } else {
        throw Exception(utf8.decode(response.bodyBytes));
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  // Record a view for a location
  Future<Map<String, dynamic>?> recordLocationView(String locationId,
      {bool isauthenticated = false}) async {
    try {
      final response = await ApiWrapper.post(
        '/files/locations/$locationId/views/',
        isauthenticated: isauthenticated,
        body: {},
      );
      print('files/locations/$locationId/views/');
      if (response.statusCode == 200 || response.statusCode == 201) {
        print(json.decode(utf8.decode(response.bodyBytes)));
        return json.decode(utf8.decode(response.bodyBytes));
      } else {
        // Silently fail for views API - don't throw to avoid disrupting user experience
        return null;
      }
    } catch (e) {
      // Silently fail for views API - don't throw to avoid disrupting user experience
      return null;
    }
  }
}
