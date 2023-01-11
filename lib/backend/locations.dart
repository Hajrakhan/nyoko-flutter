import 'dart:convert';

import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/location.dart';

class LocationData {
  //get all locations
  Future<LocationsModel> addLocation(LocationsModel location) async {
    final response = await ApiWrapper.post('/booking/location/',
        isauthenticated: true, body: location.toMap());
    if (response.statusCode == 201) {
      return LocationsModel.fromMap(json.decode(response.body));
    } else {
      throw Exception(response.body);
    }
  }
}
