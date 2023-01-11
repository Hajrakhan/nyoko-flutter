import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/models/searched.dart';

class ExploreProvider extends ChangeNotifier {
  List<SearchedModel> _explore = [];
  List<SearchedModel> get explore => _explore;

  ExploreProvider() {
    getRecommended();
  }

  Future<void> getRecommended() async {
    try {
      final explore = await SearchData().getExplorePhotographers();
      _explore = [];
      for (var i = 0; i < explore.length; i++) {
        _explore.add(explore[i]);
      }
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  //get all categories
  Future<List<BookingCatagory>> getCategories() async {
    try {
      final categories = await Bookings().getCatagories();
      return categories;
    } catch (e) {
      rethrow;
    }
  }
}
