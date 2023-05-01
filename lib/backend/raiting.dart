import 'dart:convert';

import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/reviews.dart';

class BookingReviwsData {
  //get reviews by user id
  static Future<List<ReviewsModel>> getReviewsByUserId(int id) async {
    final response = await ApiWrapper.get('/review/user/$id/');
    var data = json.decode(utf8.decode(response.bodyBytes));
    List<ReviewsModel> reviews = [];
    for (var i = 0; i < data.length; i++) {
      ReviewsModel review = ReviewsModel.fromMap(data[i]);
      reviews.add(review);
    }
    return reviews;
  }
}
