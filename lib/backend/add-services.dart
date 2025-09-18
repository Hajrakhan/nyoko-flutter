import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/Utils/functions/parse_error.dart';
import 'package:nyoko/backend/dispute.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/models/portfolio-images.dart';
import 'package:nyoko/models/quote.dart';
import 'package:nyoko/splash/auth_controller.dart';

import 'package:nyoko/Utils/functions/facebook_pixel.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/facebook-pixel-app.dart'
    as facebookPixel;

class AddServices {
  Future<String> getInTouch(Map map) async {
    try {
      final response = await ApiWrapper.post('/get_in_touch/',
          body: map, isauthenticated: false);
      var decodedJson = json.decode(response.body);

      if (response.statusCode == 201) {
        return "success";
      } else if (decodedJson.containsKey('message')) {
        return decodedJson["message"];
      } else {
        return "Try again later";
      }
    } catch (e) {
      debugPrint(e.toString());
      throw Exception(e);
    }
  }

  Future<int> postAPhoto(int locationId, int bookingItemId) async {
    try {
      final response = await ApiWrapper.put(
          '/booking/bookingItem/location/update/',
          body: {'location_id': locationId, 'booking_item_id': bookingItemId},
          isauthenticated: true);
      debugPrint(utf8.decode(response.bodyBytes));
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<Map<String, dynamic>> createQuote(
      CreateQuoteModel quote, bool isAuthenticated) async {
    try {
      final response = await ApiWrapper.post('/booking/create-quote/',
          body: quote.toJson(), isauthenticated: isAuthenticated);
      if (response.statusCode == 400) {
        var decodedJson = json.decode(response.body);
        print(decodedJson);
        if (decodedJson.containsKey("error")) {
          throw Exception(decodedJson["error"]);
        }
      }
      bool newUser =
          (json.decode(utf8.decode(response.bodyBytes))['new_user'] as bool);
      Map<String, dynamic> responseBody = {
        'status': response.statusCode,
        'new_user': newUser,
      };

      return responseBody;
    } catch (e) {
      String error = parseError(e);
      debugPrint(e.toString());
      throw Exception(error);
    }
  }
}
