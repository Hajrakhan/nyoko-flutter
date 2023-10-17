import 'dart:convert';

import 'package:flutter/material.dart';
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

  //get Reviews by booking id
  static Future<List<Review>> getReviewsByBookingId(int id) async {
    final response =
        await ApiWrapper.get('/review/$id/', isauthenticated: true);
    var data = json.decode(utf8.decode(response.bodyBytes));
    List<Review> reviews = [];
    for (var i = 0; i < data.length; i++) {
      Review review = Review.fromMap(data[i]);
      reviews.add(review);
    }
    debugPrint(reviews.toString());
    return reviews;
  }

  //post review
  static Future<int> postReview(CreateReview review) async {
    print(review);
    final response = await ApiWrapper.post('/review/',
        isauthenticated: true, body: review.toMap());
    debugPrint(response.body);
    return response.statusCode;
  }
}
