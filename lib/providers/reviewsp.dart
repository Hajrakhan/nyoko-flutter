import 'package:flutter/foundation.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/search.dart';
import 'package:provider/provider.dart';

class ReviewsProvider with ChangeNotifier {
  final List<Review> _reviews = [];
  List averageAndCount = [];
  ReviewByUserId? _reviewsByUserId;
  bool? loading;
  List<Review> get reviews {
    return [..._reviews];
  }

  ReviewByUserId? get reviewsByUserId {
    return _reviewsByUserId;
  }

  set reviews(List<Review> reviews) {
    _reviews.clear();
    _reviews.addAll(reviews);
    notifyListeners();
  }

  //refresh reviews
  void refreshReviews() {
    notifyListeners();
  }

  void addReview(Review review) {
    _reviews.add(review);
    notifyListeners();
  }

  void removeReview(int id) {
    _reviews.removeWhere((element) => element.id == id);
    notifyListeners();
  }

  Future fetchReviewsCountandAvrage() async {
    LocalStorage storage = LocalStorage('nyoko');
    int id = storage.getItem('id');
    SearchData().getPhotographerProfileById(id).then((value) => {
          averageAndCount = [value.totalRating, value.totalReviews],
          print(averageAndCount),
          notifyListeners()
        });
  }

//get all user reviews
  Future<ReviewByUserId?> fetchAllReviewsByUserId(int id) async {
    loading = true;

    List<Review>? reviews = [];
    await BookingReviwsData.getPhotogrpaherUserReviewsByUserId(id)
        .then((value) => {
              {_reviewsByUserId = value, loading = false}
            });
    notifyListeners();
    return _reviewsByUserId;
  }

  // send review
  Future<int> sendReview(CreateReview review) async {
    int status = 0;
    await BookingReviwsData.postReview(review).then((value) => {
          if (value == 201)
            {
              status = value,
            }
        });
    return status;
  }

  Future<int> replyReview(int id, String reply, int rating) async {
    int status = await BookingReviwsData.replyToReview(id, reply, rating);
    return status;
  }

  //booking reviews
  Future<List<Review>> fetchReviewsByBookingId(int id) async {
    List<Review> reviews = [];
    await BookingReviwsData.getReviewsByBookingId(id).then((value) => {
          if (value.isNotEmpty) {reviews = value}
        });
    return reviews;
  }
}
