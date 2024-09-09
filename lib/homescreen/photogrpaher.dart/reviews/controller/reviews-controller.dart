import 'package:get/get.dart';
import 'package:get/get_rx/get_rx.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/models/photogapherProfile.dart';

class ReviewsController extends GetxController {
  List<Review> reviews = [];
  List averageAndCount = [];
  Rx<ReviewByUserId> _reviewsByUserId = ReviewByUserId().obs;
  RxBool loading = false.obs;
  ReviewByUserId? allReviews;
  RxInt selectedIndex = 0.obs;
  RxBool showAllReviewsPhotographer = false.obs;
  RxBool showAllReviewsUser = false.obs;

  ReviewByUserId? get reviewsByUserId {
    return _reviewsByUserId.value;
  }

  //refresh reviews

  void addReview(Review review) {
    reviews.add(review);
  }

  void removeReview(int id) {
    reviews.removeWhere((element) => element.id == id);
  }

  Future fetchReviewsCountandAvrage() async {
    LocalStorage storage = LocalStorage('nyoko');
    int id = storage.getItem('id');
    SearchData().getPhotographerProfileById(id).then((value) => {
          averageAndCount = [value.totalRating, value.totalReviews],
          print(averageAndCount),
        });
  }

//get all user reviews
  Future<ReviewByUserId?> fetchAllReviewsByUserId(int id) async {
    loading.value = true;
    await BookingReviwsData.getPhotogrpaherUserReviewsByUserId(id)
        .then((value) => {
              {
                _reviewsByUserId.value = value,
                loading.value = false,
              }
            });

    return _reviewsByUserId.value;
  }

  // send review
  Future<int> sendReview(CreateReview review) async {
    int status = 0;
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
