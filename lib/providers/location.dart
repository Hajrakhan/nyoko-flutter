import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/locations.dart';
import 'package:nyoko/models/location.dart';

class LocationP with ChangeNotifier {
  Future<LocationsModel> addLocation(LocationsModel location) async {
    LocationData locationData = LocationData();
    final response = await locationData.addLocation(location);
    return response;
  }
}
