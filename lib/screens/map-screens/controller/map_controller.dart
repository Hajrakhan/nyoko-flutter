import 'dart:math' as Math;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:qpc/backend/search.dart';
import 'package:qpc/not-used-screen/bookings/view-bookings/models/bookings.dart';
import 'package:qpc/not-used-screen/homescreen/models/map-location-category.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:qpc/not-used-screen/homescreen/models/mapLocation.dart';

class MapController extends GetxController {
  RxBool showMap = true.obs;
  Rx<TextEditingController> searchController = TextEditingController().obs;
  ExploreLocation? selectedLocation;
  RxString selectedCategoryId = "".obs;
  RxString selectedMood = "".obs;
  RxString selectedDemographic = "".obs;
  RxString selectedType = "".obs;
  RxString selectedBudget = "".obs;
  RxString selectedTime = "".obs;
  RxString selectedTimeOfTheDay = "".obs;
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
  RxBool isGettingCurrentLocation = false.obs;
  int _searchRequestId = 0;
  String _latestSearchTerm = '';

  // Zoom and clustering state
  RxDouble currentZoom = 9.0.obs;
  RxBool showHeatmap = true.obs;
  RxList<ClusterItem> clusteredMarkers = <ClusterItem>[].obs;
  RxList<HeatmapPoint> heatmapPoints = <HeatmapPoint>[].obs;
  // Qatar-specific zoom thresholds
  static const double heatmapZoomThreshold = 14.0;
  static const double placeNameZoomThreshold =
      16.0; // show place names at zoom 18+

  // Current map center for Google Places API fallback
  RxDouble currentLatitude = 25.281997503328135.obs; // Default Doha location
  RxDouble currentLongitude = 51.5314921608459.obs;

  fetchLocationAndCategories() async {
    getFilteredCatagories();
    fetchMapLocations("",
        categoryId: "",
        latitude: currentLatitude.value,
        longitude: currentLongitude.value);
  }

  Future<LatLng?> getNearByLocationsToMyLocation() async {
    final currentLocation1 = await getCurrentLocation();
    if (currentLocation1 == null) {
      return null;
    }
    searchController.value.clear();
    mapSearchLocations.clear();
    selectedLocation = null;
    FocusManager.instance.primaryFocus?.unfocus();

    await fetchMapLocations(
      "",
      categoryId: selectedCategoryId.value,
      mood: selectedMood.value,
      latitude: currentLocation1.latitude,
      longitude: currentLocation1.longitude,
      demographic: selectedDemographic.value,
      type: selectedType.value,
      budget: selectedBudget.value,
      time: selectedTime.value,
      timeOfTheDay: selectedTimeOfTheDay.value,
    );

    showMap.value = true;
    return currentLocation1;
  }

  getFilteredCatagories() async {
    final locationCategories = await SearchData().getAllLocationCategories();
    mapLocationCategories.assignAll(locationCategories);
  }

  Future<void> fetchMapLocations(String search,
      {required String categoryId,
      String? mood,
      String? demographic,
      String? type,
      String? budget,
      String? time,
      String? timeOfTheDay,
      double? latitude,
      double? longitude}) async {
    mapLocationsLoading.value = true;
    try {
      final locations = await SearchData().getAllLocations(search,
          categoryId: categoryId,
          mood: mood,
          demographic: demographic,
          type: type,
          budget: budget,
          time: time,
          timeOfTheDay: timeOfTheDay,
          latitude: latitude,
          longitude: longitude);
      // If no locations found and we have coordinates, try Google Places API
      mapLocations.assignAll(locations);

      // Generate heatmap points if showing heatmap
      if (showHeatmap.value) {
        _generateHeatmapPoints();
      }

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

  Future<void> searchLocation(String search,
      {double? latitude, double? longitude}) async {
    final int requestId = ++_searchRequestId;
    _latestSearchTerm = search;
    mapSearchLocationsLoading.value = true;
    try {
      print(search);
      final locations = await SearchData().getAllLocations(search,
          categoryId: selectedCategoryId.value,
          mood: selectedMood.value.isNotEmpty ? selectedMood.value : null,
          demographic: selectedDemographic.value.isNotEmpty
              ? selectedDemographic.value
              : null,
          type: selectedType.value.isNotEmpty ? selectedType.value : null,
          budget: selectedBudget.value.isNotEmpty ? selectedBudget.value : null,
          time: selectedTime.value.isNotEmpty ? selectedTime.value : null,
          timeOfTheDay: selectedTimeOfTheDay.value.isNotEmpty
              ? selectedTimeOfTheDay.value
              : null,
          latitude: latitude,
          longitude: longitude);
      print("locsaitonsS: ${locations.length}");
      if (_searchRequestId != requestId || _latestSearchTerm != search) {
        return;
      }
      // If no locations found and we have coordinates, try Google Places API
      if (locations.isEmpty) {
        final googlePlaces = await SearchData().searchPlacesFromGoogle(
          search: search,
        );
        if (_searchRequestId != requestId || _latestSearchTerm != search) {
          return;
        }
        mapSearchLocations.assignAll(googlePlaces);
      } else {
        mapSearchLocations.assignAll(locations);
      }
      showMap.value = false;
      // Generate heatmap points if showing heatmap
      if (showHeatmap.value) {
        _generateHeatmapPoints();
      }
      // await control\lerMap.setMapStyle(_darkMapStyle);
    } catch (e) {
      if (_searchRequestId == requestId) {
        mapSearchLocations.clear();
      }
    } finally {
      if (_searchRequestId == requestId) {
        mapSearchLocationsLoading.value = false;
      }
    }
  }

  // Update zoom level and determine display mode
  void updateZoomLevel(double zoom) {
    currentZoom.value = zoom;
    showHeatmap.value = zoom < heatmapZoomThreshold;

    if (zoom < heatmapZoomThreshold) {
      _generateHeatmapPoints();
    } else {
      // Clear heatmap and clustering when showing individual markers
      clusteredMarkers.clear();
      heatmapPoints.clear();
    }
  }

  // Update current map center position
  void updateMapCenter(double latitude, double longitude) {
    currentLatitude.value = latitude;
    currentLongitude.value = longitude;
  }

  // Get current location with permission handling
  Future<LatLng?> getCurrentLocation() async {
    isGettingCurrentLocation.value = true;
    try {
      // Check location permission
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Get.snackbar(
          'Location Service',
          'Location services are disabled. Please enable location services.',
          snackPosition: SnackPosition.BOTTOM,
        );
        isGettingCurrentLocation.value = false;
        return null;
      }

      // Request permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          Get.snackbar(
            'Location Permission',
            'Location permissions are denied. Please enable location permissions in settings.',
            snackPosition: SnackPosition.BOTTOM,
          );
          isGettingCurrentLocation.value = false;
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        Get.snackbar(
          'Location Permission',
          'Location permissions are permanently denied. Please enable them in app settings.',
          snackPosition: SnackPosition.BOTTOM,
        );
        isGettingCurrentLocation.value = false;
        return null;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      LatLng currentLocation = LatLng(position.latitude, position.longitude);

      // Update current map center
      currentLatitude.value = position.latitude;
      currentLongitude.value = position.longitude;

      isGettingCurrentLocation.value = false;
      return currentLocation;
    } catch (e) {
      debugPrint('Error getting current location: $e');
      Get.snackbar(
        'Error',
        'Failed to get current location. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      isGettingCurrentLocation.value = false;
      return null;
    }
  }

  // Generate heatmap points with density-based sizing and intensity
  void _generateHeatmapPoints() {
    if (mapLocations.isEmpty) return;

    List<HeatmapPoint> points = [];

    // Create a grid of heatmap points based on zoom level
    double gridSize = _getHeatmapGridSize(currentZoom.value);

    // Group locations by proximity for density calculation
    Map<String, List<ExploreLocation>> locationGroups = {};

    for (ExploreLocation location in mapLocations) {
      // Round coordinates to grid for grouping
      double gridLat = (location.latitude / gridSize).round() * gridSize;
      double gridLng = (location.longitude / gridSize).round() * gridSize;
      String key =
          '${gridLat.toStringAsFixed(4)}_${gridLng.toStringAsFixed(4)}';

      if (!locationGroups.containsKey(key)) {
        locationGroups[key] = [];
      }
      locationGroups[key]!.add(location);
    }

    // Create heatmap points for each group
    locationGroups.forEach((key, locations) {
      if (locations.isNotEmpty) {
        // Calculate center point
        double avgLat =
            locations.map((l) => l.latitude).reduce((a, b) => a + b) /
                locations.length;
        double avgLng =
            locations.map((l) => l.longitude).reduce((a, b) => a + b) /
                locations.length;

        // Calculate density (number of locations in this area)
        int density = locations.length;

        // Calculate intensity based on density (0.0 to 1.0)
        double intensity = Math.min(density / 5.0,
            1.0); // Cap at 5 locations for max intensity (Snapchat-like)

        // Calculate radius based on density and zoom level
        double baseRadius = _getHeatmapBaseRadius(currentZoom.value);
        double radius = baseRadius *
            (1.0 +
                intensity *
                    2.0); // Radius varies from 1x to 3x base (Snapchat-like)

        points.add(HeatmapPoint(
          center: LatLng(avgLat, avgLng),
          radius: radius,
          intensity: intensity,
          density: density,
          locations: locations,
        ));
      }
    });

    // Performance optimization: limit number of heatmap points for very large datasets
    if (points.length > 200) {
      // Sort by density and keep only the top 200 most dense points (increased for Snapchat-like coverage)
      points.sort((a, b) => b.density.compareTo(a.density));
      points = points.take(200).toList();
    }

    heatmapPoints.assignAll(points);
  }

  // Get grid size for heatmap based on zoom level
  double _getHeatmapGridSize(double zoom) {
    // Qatar-only: a bit finer grid so density blobs are more precise
    return 0.015 / Math.pow(1.45, zoom - 9);
  }

  // Get base radius for heatmap circles based on zoom level
  double _getHeatmapBaseRadius(double zoom) {
    // Qatar-only: slightly smaller base so hotspots look crisp
    return 3800 / Math.pow(1.28, zoom - 9);
  }

  @override
  void onInit() {
    fetchLocationAndCategories();
    super.onInit();
  }
}

// Cluster item class to hold clustered data
class ClusterItem {
  final LatLng center;
  final List<ExploreLocation> locations;
  final bool isCluster;

  ClusterItem({
    required this.center,
    required this.locations,
    required this.isCluster,
  });
}

// Heatmap point class to hold heatmap data
class HeatmapPoint {
  final LatLng center;
  final double radius;
  final double intensity; // 0.0 to 1.0
  final int density;
  final List<ExploreLocation> locations;

  HeatmapPoint({
    required this.center,
    required this.radius,
    required this.intensity,
    required this.density,
    required this.locations,
  });
}
