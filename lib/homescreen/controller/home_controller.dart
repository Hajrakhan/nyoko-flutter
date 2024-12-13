import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';

class HomeController extends GetxController {
  int pageSize = 5;

  late TabController tabController;
  List<SearchedUserModel>? allSearchedUsers;
  RxList<BookmarkedUserModel> bookmarkedUsers = <BookmarkedUserModel>[].obs;
  RxBool isLoading = false.obs;
  RxList<BookingCatagory> catagories = <BookingCatagory>[].obs;

  Future<bool?>? bookmarkUser(photographerId) async {
    int? response = await UserData().bookmarkUser(photographerId);

    if (response == 200) {
      return true;
    }
    return null;
  }

  @override
  void onInit() {
    // getAllCatagories();

    super.onInit();
  }

  getAllCatagories() async {
    catagories.value = await Bookings().getCatagories();

    catagories.refresh();
  }

  openPhotographerProfile(context, id, bool? isWeb) {
    if (isWeb == true) {
      GoRouter.of(context).go(
          '${AppRoutes.photographerProfileScreen}/${decodeImageFromList(id)}',
          extra: {"fromChat": false});
    } else {
      GoRouter.of(context).go(
          '/home/AppRoutes.photographerProfileScreen/${decodeBookingId(id)}',
          extra: {"fromChat": false});
      // Navigator.of(context).push(MaterialPageRoute(
      // builder: (context) => PhotographerScreen(fromChat: false, id: id)));
    }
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
