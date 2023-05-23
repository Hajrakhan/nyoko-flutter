import 'dart:convert';

import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/photogapherProfile.dart';

class BookingReviwsData {
  //get reviews by user id
  static Future<List<Review>> getReviewsByUserId(int id) async {
    final response = await ApiWrapper.get('/review/user/$id/');
    var data = json.decode(utf8.decode(response.bodyBytes));
    List<Review> reviews = [];
    for (var i = 0; i < data.length; i++) {
      Review review = Review.fromMap(data[i]);
      reviews.add(review);
    }
    return reviews;
  }
}
