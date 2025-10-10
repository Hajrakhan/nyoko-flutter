import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/not-used-screen/homescreen/models/map-location-category.dart';
import 'package:nyoko/not-used-screen/homescreen/models/mapLocation.dart';

class MapController extends GetxController {
  RxBool showMap = true.obs;
  Rx<TextEditingController> searchController = TextEditingController().obs;
  ExploreLocation? selectedLocation;
  RxString selectedCategoryId = "".obs;
  RxString selectedMood = "".obs;
  int selectedSegment = 0; // 0: Map, 1: List

  Rx<BookingCatagory?> selectedCategory = Rx<BookingCatagory?>(null);
  // Map Locations State
  RxList<ExploreLocation> mapLocations = <ExploreLocation>[].obs;
  Rx<RecommendedLocation> recomendedLocations = RecommendedLocation().obs;
  RxList<ExploreLocation> likedLocations = <ExploreLocation>[].obs;

  RxList<MapLocationCategory> mapLocationCategories =
      <MapLocationCategory>[].obs;

  RxList<ExploreLocation> mapSearchLocations = <ExploreLocation>[].obs;

  RxBool mapLocationsLoading = false.obs;
  RxBool mapSavedLoading = false.obs;
  RxBool mapRecomendedLoading = false.obs;

  RxBool mapSearchLocationsLoading = false.obs;

  fetchLocationAndCategories() async {
    getFilteredCatagories();
    fetchMapLocations("", categoryId: "");
  }

  getFilteredCatagories() async {
    final locationCategories = await SearchData().getAllLocationCategories();
    mapLocationCategories.assignAll(locationCategories);
  }

  Future<void> fetchMapLocations(String search,
      {required String categoryId, String? mood}) async {
    mapLocationsLoading.value = true;
    try {
      final locations = await SearchData()
          .getAllLocations(search, categoryId: categoryId, mood: mood);
      mapLocations.assignAll(locations);

      // await control\lerMap.setMapStyle(_darkMapStyle);
    } catch (e) {
      mapLocations.clear();
    } finally {
      mapLocationsLoading.value = false;
    }
  }

  Future<void> fetchRecomededMapLocations() async {
    mapRecomendedLoading.value = true;
    try {
      final locations = await SearchData().getRecomendedLocations();
      recomendedLocations.value = locations ?? RecommendedLocation();
      // await control\lerMap.setMapStyle(_darkMapStyle);
    } catch (e) {
      mapLocations.clear();
    } finally {
      mapRecomendedLoading.value = false;
    }
  }

  Future<void> fetchLikedMapLocations() async {
    mapSavedLoading.value = true;
    try {
      final locations = await SearchData().getLikedLocations();
      likedLocations.value = locations ?? [];
      // await control\lerMap.setMapStyle(_darkMapStyle);
    } catch (e) {
      mapLocations.clear();
    } finally {
      mapSavedLoading.value = false;
    }
  }

  Future<void> searchLocation(String search) async {
    mapSearchLocationsLoading.value = true;
    try {
      final locations = await SearchData().getAllLocations(search,
          categoryId: "",
          mood: selectedMood.value.isNotEmpty ? selectedMood.value : null);
      mapSearchLocations.assignAll(locations);
      // await control\lerMap.setMapStyle(_darkMapStyle);
    } catch (e) {
      mapSearchLocations.clear();
    } finally {
      mapSearchLocationsLoading.value = false;
    }
  }

  @override
  void onInit() {
    fetchLocationAndCategories();
    super.onInit();
  }
}
