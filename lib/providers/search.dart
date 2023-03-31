import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/searched.dart';
import 'package:nyoko/models/searchedUser.dart';
import 'package:nyoko/models/user.dart';

class SearchP with ChangeNotifier {
  bool _loading = false;
  List<SearchedUserModel> _searched = [];
  List<SearchedUserModel> get searched => _searched;
  bool get loading => _loading;

  //filter searched photographers
  //filter by category
  void filterByCatagory(int id) {
    _searched = _searched
        .where((element) =>
            element.bookingItems!
                .where((element) => element.catagoryId == id)
                .toList()
                .length >
            0)
        .toList();
    notifyListeners();
  }

  void setSearched(List<SearchedUserModel> searched) {
    _searched = searched;
    notifyListeners();
  }

  void addSearched(SearchedUserModel searched) {
    _searched.insert(0, searched);
    notifyListeners();
  }

  void clearSearched() {
    _searched = [];
    notifyListeners();
  }

  //get searched photographers
  Future<void> getPhotographersonSearch(String search,
      {String? cid, String? gender, String? minPrice, String? maxPrice}) async {
    _loading = true;
    await SearchData()
        .searchUser(search, date: DateTime.now().toString())
        .then((value) => {_loading = false, setSearched(value)});
  }

  //get searched photographers bu username retern usermodel list
  Future<List<UserModel>> getPhotographerByUsername(String search) async {
    _loading = true;
    List<UserModel> searched =
        await SearchData().searchPhotographerUsername(search);
    return searched;
  }

  //retern photographer profile by id
  Future<PhotographerFullProfile> getPhotographerProfile(int id) async {
    _loading = true;
    PhotographerFullProfile searched =
        await SearchData().getPhotographerProfileById(id);
    return searched;
  }
}
