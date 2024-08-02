import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/models/photogapherProfile.dart';

class BookingReviwsData {
  //get reviews by user id
  static Future<ReviewByUserId> getPhotogrpaherUserReviewsByUserId(
      int id) async {
    try {
      final response = await ApiWrapper.get('/review/user/$id/');
      ReviewByUserId reviewByUserId =
          reviewByUserIdFromJson(utf8.decode(response.bodyBytes));
      return reviewByUserId;
    } catch (e) {
      throw Exception(e);
    }
  }

  // static Future<List<Review>> getReviewsByUserId(int id) async {
  //   try {
  //     final response = await ApiWrapper.get('/review/user/$id/');
  //     var data = json.decode(utf8.decode(response.bodyBytes));
  //     List<Review> reviews = [];
  //     ReviewByUserId reviewByUserId = reviewByUserIdFromJson(response.body);
  //     reviews = reviewByUserId.photographer! + reviewByUserId.user!;
  //     return reviews;
  //   } catch (e) {
  //     throw Exception(e);
  //   }
  // }

  //get Reviews by booking id
  static Future<List<Review>> getReviewsByBookingId(int id) async {
    try {
      final response =
          await ApiWrapper.get('/review/$id/', isauthenticated: true);
      var data = json.decode(utf8.decode(response.bodyBytes));
      List<Review> reviews = [];
      for (var i = 0; i < data.length; i++) {
        Review review = Review.fromMap(data[i]);
        reviews.add(review);
      }
      return reviews;
    } catch (e) {
      throw Exception(e);
    }
  }

  //post review
  static Future<int> postReview(CreateReview review) async {
    try {
      final response = await ApiWrapper.post('/review/',
          isauthenticated: true, body: review.toMap());
      debugPrint(response.body);
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  //reply to review
  static Future<int> replyToReview(
      {required int reviewId,
      required String reply,
      required int photographerRating}) async {
    try {
      final response = await ApiWrapper.post('/review/reply',
          isauthenticated: true,
          body: {
            'review_id': reviewId,
            'reply': reply,
            'photographer_rating': photographerRating
          });

      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }
}
