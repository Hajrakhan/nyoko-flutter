import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:qpc/backend/add-services.dart';
import 'package:qpc/Utils/functions/facebook_pixel.dart'
    if (dart.library.io) 'package:qpc/Utils/functions/facebook-pixel-app.dart'
    as facebookPixel;
import 'package:qpc/backend/bookings.dart';
import 'package:qpc/backend/itinerary-services.dart';
import 'package:qpc/backend/search.dart';
import 'package:qpc/models/itineraries.dart';
import 'package:qpc/not-used-screen/bookings/view-bookings/models/bookings.dart';

class ItineraryController extends GetxController {
  RxBool mapRecomendedLoading = false.obs;
  RxList<Itinerary> itineraries = RxList<Itinerary>();

  Future<void> fetchItineraries() async {
    mapRecomendedLoading.value = true;
    try {
      final locations = await ItineraryServices().getItinieraries();
      itineraries.value = locations ?? [];
    } catch (e) {
      itineraries.clear();
    } finally {
      mapRecomendedLoading.value = false;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}
