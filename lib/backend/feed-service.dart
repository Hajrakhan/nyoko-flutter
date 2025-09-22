import 'dart:convert';
import 'package:get/get.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/screens/feed-screen/feed-screen.dart';
import 'package:nyoko/splash/auth_controller.dart';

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
      final response = await ApiWrapper.get(
          '/files/feed/?page_size=$pageSize&page=$page',
          isauthenticated: Get.find<AuthController>().isLoggedIn.value);
      print(
        '/files/feed/?page_size=$pageSize&page=$page',
      );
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
