import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:nyoko/backend/add-services.dart';
import 'package:nyoko/Utils/functions/facebook_pixel.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/facebook-pixel-app.dart'
    as facebookPixel;
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/itinerary-services.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/models/itineraries.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/models/bookings.dart';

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
