import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/models/reviews.dart';

class ReviewsProvider with ChangeNotifier {
  List<ReviewsModel> _reviews = [];

  List<ReviewsModel> get reviews {
    return [..._reviews];
  }

  void addReview(ReviewsModel review) {
    _reviews.add(review);
    notifyListeners();
  }

  void removeReview(int id) {
    _reviews.removeWhere((element) => element.id == id);
    notifyListeners();
  }

  Future<List> fetchReviewsCountandAvrage(int? id) async {
    double avrage = 0.0;
    int count = 0;
    var revs = await BookingReviwsData.getReviewsByUserId(id!).then((value) => {
          if (value.isNotEmpty)
            {
              for (var i = 0; i < value.length; i++)
                {
                  avrage += value[i].rating,
                  count += 1,
                },
              avrage = avrage / count,
            }
        });
    //round the avrage to 2 decimal places
    avrage = double.parse(avrage.toStringAsFixed(2));
    return [avrage, count];
  }
}
