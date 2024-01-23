import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/searchedUser.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:provider/provider.dart';

class SearchP with ChangeNotifier {
  bool _loading = false;
  List<SearchedUserModel> _searched = [];
  List<SearchedUserModel> _inyourAO = [];
  List<SearchedUserModel> get searched => _searched;
  UserP userP = UserP();

  List<SearchedUserModel> get inyourAO => _inyourAO;
  bool get loading => _loading;

  //filter searched photographers
  //filter by category
  void filterByCatagory(int id) {
    _searched = _searched
        .where((element) => element.bookingItems!
            .where((element) => element.catagoryId == id)
            .toList()
            .isNotEmpty)
        .toList();
    notifyListeners();
  }

  void setSearched(List<SearchedUserModel> searched) {
    _searched = searched;
    notifyListeners();
  }

  void setInyourAO(List<SearchedUserModel> inyourAO) {
    _inyourAO = inyourAO;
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
        .then((value) => {
              _loading = false,
              setSearched(value),
            });
  }

  Future<void> getInyourAO(String search,
      {String? cid, String? gender, String? minPrice, String? maxPrice}) async {
    _loading = true;
    List<int>? savedUsers = await userP.getSavedList();
    print('saved users list is savedUsers');
    await SearchData()
        .searchUser(search, date: DateTime.now().toString())
        .then((value) => {
              // if (savedUsers!.length > 0)
              //   {
              //     for (SearchedUserModel temp in value)
              //       {
              //         if (savedUsers!.contains(temp.photographer!.id))
              //           {temp.isBookmarked = true}
              //         else
              //           {temp.isBookmarked = false}
              //       }
              //   },
              setInyourAO(value),
              _loading = false,
            });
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
