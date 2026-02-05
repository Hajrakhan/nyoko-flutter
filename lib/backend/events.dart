import 'dart:convert';
import 'package:qap/Utils/functions/api.dart';
import 'package:qap/models/event.dart';

class EventsService {
  /// List all events (public endpoint)
  /// Query Parameters: location_id, status, search, upcoming_only
  Future<EventsResponse> getEvents({
    String? locationId,
    String? status,
    String? search,
    bool? upcomingOnly,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (locationId != null) queryParams['location_id'] = locationId;
      if (status != null) queryParams['status'] = status;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (upcomingOnly != null) {
        queryParams['upcoming_only'] = upcomingOnly.toString();
      }

      final queryString = queryParams.isEmpty
          ? ''
          : '?${queryParams.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';

      final response = await ApiWrapper.get(
        '/events/',
        isauthenticated: false,
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return EventsResponse.fromJson(data);
      } else {
        throw Exception('Failed to fetch events: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching events: $e');
    }
  }

  /// Get events near user location
  /// Query Parameters: latitude, longitude, radius (optional), upcoming_only (optional)
  Future<EventsResponse> getEventsNearMe({
    required double latitude,
    required double longitude,
    double? radius,
    bool? upcomingOnly,
  }) async {
    try {
      final queryParams = <String, String>{
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
      };
      if (radius != null) queryParams['radius'] = radius.toString();
      if (upcomingOnly != null) {
        queryParams['upcoming_only'] = upcomingOnly.toString();
      }

      final queryString =
          '?${queryParams.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';

      final response = await ApiWrapper.get(
        '/events/near-me/$queryString',
        isauthenticated: false,
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return EventsResponse.fromJson(data);
      } else {
        throw Exception(
            'Failed to fetch nearby events: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching nearby events: $e');
    }
  }

  /// Get event details by ID
  Future<Event> getEventById(int eventId) async {
    try {
      final response = await ApiWrapper.get(
        '/events/$eventId/',
        isauthenticated: false,
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return Event.fromJson(data);
      } else {
        throw Exception('Failed to fetch event: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching event: $e');
    }
  }

  /// Get event details by slug
  Future<Event> getEventBySlug(String slug) async {
    try {
      final response = await ApiWrapper.get(
        '/events/slug/$slug/',
        isauthenticated: false,
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return Event.fromJson(data);
      } else {
        throw Exception('Failed to fetch event: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching event: $e');
    }
  }

  /// Check ticket availability
  Future<Map<String, dynamic>> checkTicketAvailability({
    required int eventId,
    int quantity = 1,
  }) async {
    try {
      final queryParams = <String, String>{
        'event_id': eventId.toString(),
        'quantity': quantity.toString(),
      };

      final queryString =
          '?${queryParams.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';

      final response = await ApiWrapper.get(
        '/tickets/availability/$queryString',
        isauthenticated: false,
      );

      if (response.statusCode == 200) {
        return json.decode(utf8.decode(response.bodyBytes));
      } else {
        throw Exception('Failed to check availability: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error checking ticket availability: $e');
    }
  }
}
