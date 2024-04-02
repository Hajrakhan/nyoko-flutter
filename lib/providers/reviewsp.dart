import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/models/photogapherProfile.dart';

class ReviewsProvider with ChangeNotifier {
  final List<Review> _reviews = [];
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

  Future<List> fetchReviewsCountandAvrage(int? id, bool? isPhotographer) async {
    double avrage = 0.0;
    int count = 0;
    await BookingReviwsData.getPhotogrpaherUserReviewsByUserId(id!)
        .then((value) => {
              if (isPhotographer == true)
                {reviews = value.photographer!}
              else
                {reviews = value.user!},
              if (reviews.isNotEmpty)
                {
                  for (var i = 0; i < reviews.length; i++)
                    {
                      avrage += double.parse(reviews[i].rating.toString()),
                      count += 1,
                    },
                  avrage = avrage / count,
                }
            });
    //round the avrage to 2 decimal places
    avrage = double.parse(avrage.toStringAsFixed(2));
    return [avrage, count];
  }

//get all user reviews
  Future<List<Review>> fetchAllReviewsByUserId(int id) async {
    loading = true;

    List<Review>? reviews = [];
    await BookingReviwsData.getPhotogrpaherUserReviewsByUserId(id)
        .then((value) => {
              {_reviewsByUserId = value, loading = false}
            });
    reviews = _reviewsByUserId!.photographer!;
    reviews = reviews + _reviewsByUserId!.user!;
    notifyListeners();
    return reviews;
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
