import 'dart:convert';

import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/location.dart';

class LocationData {
  //get all locations
  Future<LocationsModel> addLocation(LocationsModel location) async {
    final response = await ApiWrapper.post('/booking/location/',
        isauthenticated: true, body: location.toMap());
    if (response.statusCode == 201) {
      return LocationsModel.fromMap(
          json.decode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception(utf8.decode(response.bodyBytes));
    }
  }

  //update Package Location
  Future<LocationsModel> updateLocation(LocationsModel location) async {
    final response = await ApiWrapper.put('/booking/location/',
        isauthenticated: true, body: location.toMap());
    if (response.statusCode == 200) {
      return LocationsModel.fromMap(
          json.decode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception(utf8.decode(response.bodyBytes));
    }
  }
}
