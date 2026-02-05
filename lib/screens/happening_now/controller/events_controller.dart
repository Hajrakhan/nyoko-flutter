import 'package:get/get.dart';
import 'package:qap/backend/events.dart';
import 'package:qap/models/event.dart';
import 'package:geolocator/geolocator.dart';

class EventsController extends GetxController {
  final EventsService _eventsService = EventsService();

  final RxList<Event> events = <Event>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxInt totalCount = 0.obs;

  // Filter states
  final RxString selectedLocationId = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxBool upcomingOnly = true.obs;
  final RxBool useNearMe = false.obs;

  // Location for near-me search
  Position? _userPosition;

  @override
  void onInit() {
    super.onInit();
    fetchEvents();
  }

  Future<void> fetchEvents() async {
    try {
      isLoading.value = true;
      error.value = '';

      EventsResponse response;

      if (useNearMe.value && _userPosition != null) {
        // Fetch events near user
        response = await _eventsService.getEventsNearMe(
          latitude: _userPosition!.latitude,
          longitude: _userPosition!.longitude,
          radius: 5.0, // 5km default radius
          upcomingOnly: upcomingOnly.value,
        );
      } else {
        // Fetch all events with filters
        response = await _eventsService.getEvents(
          locationId: selectedLocationId.value.isEmpty
              ? null
              : selectedLocationId.value,
          status: 'published', // Only show published events
          search: searchQuery.value.isEmpty ? null : searchQuery.value,
          upcomingOnly: upcomingOnly.value,
        );
      }

      events.value = response.events;
      totalCount.value = response.count;
    } catch (e) {
      error.value = 'Failed to load events: ${e.toString()}';
      events.clear();
      totalCount.value = 0;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        error.value = 'Location services are disabled';
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          error.value = 'Location permissions denied';
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        error.value = 'Location permissions permanently denied';
        return;
      }

      _userPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (useNearMe.value) {
        await fetchEvents();
      }
    } catch (e) {
      error.value = 'Failed to get location: ${e.toString()}';
    }
  }

  void toggleUpcomingOnly() {
    upcomingOnly.value = !upcomingOnly.value;
    fetchEvents();
  }

  void toggleNearMe() {
    useNearMe.value = !useNearMe.value;
    if (useNearMe.value && _userPosition == null) {
      getCurrentLocation();
    } else {
      fetchEvents();
    }
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
    fetchEvents();
  }

  void setLocationFilter(String? locationId) {
    selectedLocationId.value = locationId ?? '';
    fetchEvents();
  }

  void clearFilters() {
    selectedLocationId.value = '';
    searchQuery.value = '';
    upcomingOnly.value = true;
    useNearMe.value = false;
    fetchEvents();
  }

  Future<Event?> getEventDetails(int eventId) async {
    try {
      return await _eventsService.getEventById(eventId);
    } catch (e) {
      error.value = 'Failed to load event details: ${e.toString()}';
      return null;
    }
  }

  Future<Event?> getEventDetailsBySlug(String slug) async {
    try {
      return await _eventsService.getEventBySlug(slug);
    } catch (e) {
      error.value = 'Failed to load event details: ${e.toString()}';
      return null;
    }
  }
}
