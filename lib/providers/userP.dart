import 'package:flutter/foundation.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/availibility.dart';
import 'package:nyoko/models/blocked.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/checklist.dart';
import 'package:nyoko/models/user.dart';

class UserP extends ChangeNotifier {
  UserModel _user = UserModel();
  List<BlockedModel> blockedUsers = [];
  UserModel get user => _user;
  bool? isLoading = false;
  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }

  void clearUser() {
    _user = UserModel();
    notifyListeners();
  }

  //get user data by id
  Future<UserModel> getUserData(int id) async {
    var response = await UserData().getUserData(id);
    //return data
    return UserModel.fromJson(response);
  }

  //save user data
  Future<int> saveUserData(int user) async {
    var response = await UserData().bookmarkUser(user);
    //return data
    return response;
  }

  //get saved user data
  Future<List<int>?> getSavedList() async {
    List<int>? savedUsers = [];

    List<BookmarkedUserModel> response = await getSavedUserData();
    for (BookmarkedUserModel i in response) {
      savedUsers!.add(i.bookmarkedUser!.id!);
    }
    //return data
    return savedUsers;
  }

  //get saved user data
  Future<List<BookmarkedUserModel>> getSavedUserData() async {
    List<BookmarkedUserModel> response = await UserData().getBookmarkUser();

    //return data
    return response;
  }

  Future<int> setAvailability(SetAvailibityModel model) async {
    var response = await UserData().setAvailability(model);
    return response;
  }

  //get currency from local storage
  Future<String> getCurrency() async {
    LocalStorage storage = LocalStorage('nyoko');
    await storage.ready;
    String currency = storage.getItem('currency') ?? 'USD';
    return currency;
  }

  Future getBlockedUsers() async {
    isLoading = true;
    UserData().getBlockedUsers().then((value) {
      blockedUsers = value;
      isLoading = false;
      notifyListeners();
    });
  }
}
