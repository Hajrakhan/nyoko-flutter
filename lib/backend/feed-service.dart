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
import 'package:nyoko/screens/feed-screen/feed-screen.dart';
import 'package:nyoko/splash/auth_controller.dart';

import 'package:nyoko/Utils/functions/facebook_pixel.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/facebook-pixel-app.dart'
    as facebookPixel;

class FeedService {
  //call the getBookings api on init

  //get all bookings
  Future<FeedResponse>? getFeed({
    int page = 1,
    int pageSize = 20,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'page_size': pageSize.toString(),
    };
    try {
      final response =
          await ApiWrapper.get('/files/feed/', isauthenticated: false);

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return FeedResponse.fromJson(data);
      } else {
        throw Exception('Feed fetch failed');
      }
    } catch (e) {
      throw Exception('Feed fetch failed');
    }
  }

  Future<int> bookmarkFeedItem(String id, String type) async {
    try {
      var response = await ApiWrapper.post('/files/bookmark-feed/',
          isauthenticated: true, body: {'id': id, "type": type});
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }
}
