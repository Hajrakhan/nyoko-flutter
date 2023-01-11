import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/models/searched.dart';

class SearchP with ChangeNotifier {
  bool _loading = false;
  List<SearchedModel> _searched = [];
  List<SearchedModel> get searched => _searched;
  bool get loading => _loading;

  void setSearched(List<SearchedModel> searched) {
    _searched = searched;
    notifyListeners();
  }

  void addSearched(SearchedModel searched) {
    _searched.insert(0, searched);
    notifyListeners();
  }

  void clearSearched() {
    _searched = [];
    notifyListeners();
  }

  //get searched photographers
  Future<void> getSearchedPhotographers(String search, {String? date}) async {
    print('searching');
    _loading = true;
    final searched = await SearchData()
        .searchPhotographers(search, date: DateTime.now().toString())
        .then((value) => {
              _loading = false,
              setSearched(value),
            });
  }
}
