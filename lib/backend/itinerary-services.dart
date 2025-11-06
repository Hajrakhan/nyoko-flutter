import 'dart:convert';

import 'package:nyoko/Utils/functions/api.dart';
import 'package:http/http.dart' as http;
import 'package:nyoko/models/itineraries.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/models/bookings.dart';

class ItineraryServices {
  Future<List<Itinerary>> getItinieraries() async {
    try {
      final response =
          await ApiWrapper.get('/files/itineraries/', isauthenticated: true);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<Itinerary> itineraries = [];
        ItineraryResponse response1 = ItineraryResponse.fromJson(data);
        itineraries.addAll(response1.itineraries);
        return itineraries;
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  // Onboarding API
  static Future<http.Response> createItinerary({
    required String customerEmail,
    String? name,
    String? phone,
    required int category,
    String? action,
    String? budget,
    String? startDate,
    String? endDate,
    String? startTime,
    String? endTime,
    int? duration,
    String? spacificInstructions,
    String? caution,
    String? withWho,
  }) async {
    final body = {
      'customer_email': customerEmail,
      if (name != null && name.isNotEmpty) 'name': name,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
      'category': category,
      if (action != null && action.isNotEmpty) 'action': action,
      if (budget != null && budget.isNotEmpty) 'budget': budget,
      if (startDate != null && startDate.isNotEmpty) 'start_date': startDate,
      if (endDate != null && endDate.isNotEmpty) 'end_date': endDate,
      if (startTime != null && startTime.isNotEmpty) 'start_time': startTime,
      if (endTime != null && endTime.isNotEmpty) 'end_time': endTime,
      if (duration != null) 'duration': duration,
      if (spacificInstructions != null && spacificInstructions.isNotEmpty)
        'spacific_instructions': spacificInstructions,
      if (caution != null && caution.isNotEmpty) 'caution': caution,
      if (withWho != null && withWho.isNotEmpty) 'with_who': withWho,
    };

    return await ApiWrapper.post('/files/itinerary/create/',
        body: body, isauthenticated: false);
  }

  // OTP Verification API
  static Future<http.Response> verifyOtpOnboarding({
    required String email,
    required String otp,
  }) async {
    final body = {
      'email': email,
      'otp': otp,
    };

    return await ApiWrapper.post('/user/verify/otp/',
        body: body, isauthenticated: false);
  }

  // Get specific itinerary by ID
  static Future<http.Response> getItineraryById(int itineraryId) async {
    return await ApiWrapper.get('/files/itinerary/$itineraryId/',
        isauthenticated: true);
  }

  // Add location to itinerary
  static Future<http.Response> addLocationToItinerary({
    required int itineraryId,
    required int locationId,
    int? order,
  }) async {
    final body = {
      'location_id': locationId,
      if (order != null) 'order': order,
    };

    return await ApiWrapper.post('/files/itinerary/$itineraryId/add-location/',
        body: body, isauthenticated: true);
  }

  // Remove location from itinerary
  static Future<http.Response> deleteItinerary({
    required int itineraryId,
  }) async {
    final body = {
      'itinerary_id': '$itineraryId',
    };

    return await ApiWrapper.delete('/files/itinerary/$itineraryId/delete/',
        body: Map<String, String>.from(body), isauthenticated: true);
  }

  // Remove location from itinerary
  static Future<http.Response> removeLocationFromItinerary({
    required int itineraryId,
    required int locationId,
  }) async {
    final body = {
      'location_id': '$locationId',
    };

    return await ApiWrapper.delete(
        '/files/itinerary/$itineraryId/remove-location/',
        body: Map<String, String>.from(body),
        isauthenticated: true);
  }

  // Sort locations in itinerary
  static Future<http.Response> sortItineraryLocations({
    required int itineraryId,
    required List<Map<String, int>> locationOrders,
  }) async {
    final body = {
      'location_orders': locationOrders,
    };

    return await ApiWrapper.put('/files/itinerary/$itineraryId/sort-locations/',
        body: body, isauthenticated: true);
  }
}
