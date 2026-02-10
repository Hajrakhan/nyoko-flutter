import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';

class HomeController extends GetxController {
  int pageSize = 5;

  late TabController tabController;
  List<SearchedUserModel>? allSearchedUsers;
  RxList<BookmarkedUserModel> bookmarkedUsers = <BookmarkedUserModel>[].obs;
  RxBool isLoading = false.obs;
  RxList<BookingCatagory> categories = <BookingCatagory>[].obs;
  Rx<BookingCatagory?> selectedCategory = Rx<BookingCatagory?>(null);

  Future<bool?>? bookmarkUser(photographerId) async {
    int? response = await UserData().bookmarkUser(photographerId);

    if (response == 200) {
      return true;
    }
    return null;
  }

  @override
  void onInit() {
    getAllCategories();
    super.onInit();
  }

  getAllCategories() async {
    categories.value = await Bookings().getFilteredCatagories();
    categories.refresh();
  }

  getBookMarkedPhotographers() async {
    isLoading.value = true;
    bookmarkedUsers.value = await UserData().getBookmarkUser();
    isLoading.value = false;
  }

  //get searched photographers bu username retern usermodel list
  Future<List<UserModel>> getPhotographerByUsername(String search) async {
    List<UserModel> searched =
        await SearchData().searchPhotographerUsername(search);
    return searched;
  }
}
