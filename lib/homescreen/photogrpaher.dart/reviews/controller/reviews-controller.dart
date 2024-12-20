import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/models/photogapherProfile.dart';

class ReviewsController extends GetxController {
  List<Review> reviews = [];
  List averageAndCount = [];
  final Rx<ReviewByUserId> _reviewsByUserId = ReviewByUserId().obs;
  RxBool loading = false.obs;
  ReviewByUserId? allReviews;
  RxInt selectedIndex = 0.obs;
  RxBool showAllReviewsPhotographer = false.obs;
  RxBool showAllReviewsUser = false.obs;

  ReviewByUserId? get reviewsByUserId {
    return _reviewsByUserId.value;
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

  //booking reviews
  Future<List<Review>> fetchReviewsByBookingId(int id) async {
    List<Review> reviews = [];
    await BookingReviwsData.getReviewsByBookingId(id).then((value) => {
          if (value.isNotEmpty) {reviews = value}
        });
    return reviews;
  }
}
