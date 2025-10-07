import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:nyoko/models/review.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/Utils/consts/env_file.dart';

class ReviewController extends GetxController {
  final RxList<Review> reviews = <Review>[].obs;
  final RxList<Review> localReviews = <Review>[].obs;

  final Rx<ReviewSummary?> reviewSummary = Rx<ReviewSummary?>(null);
  final RxBool isLoading = false.obs;
  final RxString selectedTab = 'all'.obs;
  final RxString error = ''.obs;
  final RxString googlePlacesId = ''.obs;
  final RxString currentLocationId = ''.obs;

  @override
  void onInit() {
    selectedTab.value = 'all';
    super.onInit();
  }

  Future<void> fetchReviews(String locationId, {String? googlePlacesId}) async {
    try {
      isLoading.value = true;
      error.value = '';
      currentLocationId.value = locationId;

      if (googlePlacesId != null) {
        this.googlePlacesId.value = googlePlacesId;
      }

      List<Review> allReviews = [];

      // Fetch local reviews
      localReviews.value = await _fetchLocalReviews(locationId);
      allReviews.addAll(localReviews);

      // Fetch Google reviews if Google Places ID is available
      if (googlePlacesId != null && googlePlacesId.isNotEmpty) {
        List<Review> googleReviews = await _fetchGoogleReviews(googlePlacesId);
        allReviews.addAll(googleReviews);
      }

      // Filter reviews based on selected tab
      List<Review> filteredReviews = allReviews;
      if (selectedTab.value != 'all') {
        ReviewType type = ReviewType.values.firstWhere(
          (e) => e.name == selectedTab.value,
          orElse: () => ReviewType.app,
        );
        filteredReviews =
            allReviews.where((review) => review.type == type).toList();
      }

      reviews.value = filteredReviews;
      _updateReviewSummary(allReviews);
    } catch (e) {
      error.value = 'Failed to load reviews. Please try again.';
      print('Error fetching reviews: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch local reviews from your API
  Future<List<Review>> _fetchLocalReviews(String locationId) async {
    try {
      final response = await ApiWrapper.get(
        '/files/location-reviews/$locationId/',
        isauthenticated: false,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> results = data['results'] ?? [];

        return results.map((json) => Review.fromLocalApiJson(json)).toList();
      } else {
        print('Failed to fetch local reviews: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error fetching local reviews: $e');
      return [];
    }
  }

  // Fetch Google reviews using Google Places API
  Future<List<Review>> _fetchGoogleReviews(String googlePlacesId) async {
    try {
      final apiKey = envConsts().GOOGLE_MAP_API_KEY;

      final response = await http.get(Uri.parse(
        'https://maps.googleapis.com/maps/api/place/details/json?place_id=$googlePlacesId&fields=reviews&key=$apiKey',
      ));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'OK' && data['result'] != null) {
          final List<dynamic> googleReviews = data['result']['reviews'] ?? [];

          return googleReviews
              .map((json) => Review.fromGoogleMapsJson(json))
              .toList();
        }
      }

      print('Failed to fetch Google reviews: ${response.statusCode}');
      return [];
    } catch (e) {
      print('Error fetching Google reviews: $e');
      return [];
    }
  }

  // Submit a new review to local API
  Future<bool> submitReview({
    required String locationId,
    required int rating,
    String? reviewText,
  }) async {
    try {
      isLoading.value = true;
      error.value = '';

      final body = {
        'location': int.parse(locationId),
        'rating': rating,
        if (reviewText != null && reviewText.isNotEmpty)
          'review_text': reviewText,
      };

      final response = await ApiWrapper.post(
        '/files/location-review/add/',
        body: body,
        isauthenticated: true,
      );

      if (response.statusCode == 201) {
        // Refresh reviews after successful submission
        await fetchReviews(locationId, googlePlacesId: googlePlacesId.value);
        return true;
      } else {
        final data = jsonDecode(response.body);
        error.value = data['message'] ?? 'Failed to submit review';
        return false;
      }
    } catch (e) {
      error.value = 'Failed to submit review. Please try again.';
      print('Error submitting review: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Update review summary statistics
  void _updateReviewSummary(List<Review> allReviews) {
    if (allReviews.isEmpty) {
      reviewSummary.value = null;
      return;
    }

    double totalRating = 0;
    Map<ReviewType, int> reviewsByType = {};
    Map<int, int> ratingDistribution = {};

    for (var review in allReviews) {
      totalRating += review.rating;

      // Count by type
      reviewsByType[review.type] = (reviewsByType[review.type] ?? 0) + 1;

      // Count by rating
      int rating = review.rating.round();
      ratingDistribution[rating] = (ratingDistribution[rating] ?? 0) + 1;
    }

    reviewSummary.value = ReviewSummary(
      averageRating: totalRating / allReviews.length,
      totalReviews: allReviews.length,
      reviewsByType: reviewsByType,
      ratingDistribution: ratingDistribution,
    );
  }

  void changeTab(String tab) {
    selectedTab.value = tab;
    if (currentLocationId.value.isNotEmpty) {
      fetchReviews(currentLocationId.value,
          googlePlacesId: googlePlacesId.value);
    }
  }

  List<Review> getFilteredReviews() {
    if (selectedTab.value == 'all') {
      return reviews;
    }

    ReviewType type = ReviewType.values.firstWhere(
      (e) => e.name == selectedTab.value,
      orElse: () => ReviewType.app,
    );

    return reviews.where((review) => review.type == type).toList();
  }

  String getTabDisplayName(String tab) {
    switch (tab) {
      case 'all':
        return 'All Reviews';
      case 'app':
        return 'App Reviews';
      case 'google':
        return 'Google Reviews';
      case 'tripadvisor':
        return 'TripAdvisor';
      default:
        return 'All Reviews';
    }
  }

  String getReviewTypeIcon(ReviewType type) {
    switch (type) {
      case ReviewType.google:
        return 'assets/icons/google_icon.png';
      case ReviewType.tripadvisor:
        return 'assets/icons/tripadvisor_icon.png';
      case ReviewType.app:
        return 'assets/icons/logo.jpg';
    }
  }

  // Get user's reviews
  Future<List<Review>> getUserReviews({int page = 1, int pageSize = 20}) async {
    try {
      final response = await ApiWrapper.get(
        '/files/user-reviews/?page=$page&page_size=$pageSize',
        isauthenticated: true,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> results = data['results'] ?? [];

        return results.map((json) => Review.fromLocalApiJson(json)).toList();
      } else {
        print('Failed to fetch user reviews: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error fetching user reviews: $e');
      return [];
    }
  }

  // Refresh reviews for current location
  Future<void> refreshReviews() async {
    if (currentLocationId.value.isNotEmpty) {
      await fetchReviews(currentLocationId.value,
          googlePlacesId: googlePlacesId.value);
    }
  }

  // Check if user has already reviewed this location
  bool hasUserReviewed() {
    return reviews.any((review) => review.type == ReviewType.app);
  }

  // Get user's review for current location
  Review? getUserReview() {
    try {
      return reviews.firstWhere((review) => review.type == ReviewType.app);
    } catch (e) {
      return null;
    }
  }
}
