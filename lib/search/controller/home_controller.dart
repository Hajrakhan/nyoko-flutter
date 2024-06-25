import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/search/photogrpaher_profile.dart/photographer.dart';
import 'package:nyoko/search/models/searchedUser.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

class HomeController extends GetxController {
  Rx<TextEditingController> searchController = TextEditingController().obs;
  Rx<int> pageSize = 8.obs;
  Rx<PagingController<int, SearchedUserModel>> pagingController =
      Rx(PagingController(firstPageKey: 0));
  List<SearchedUserModel>? allSearchedUsers;
  RxList<BookmarkedUserModel> bookmarkedUsers = <BookmarkedUserModel>[].obs;
  RxBool isLoading = false.obs;
  Future<void> getPhotographerForHomeScreen(
      int pageKey, String searchLocation) async {
    try {
      List<SearchedUserModel>? newItems =
          await getInyourAO(searchLocation, pageKey: pageKey);
      final isLastPage = newItems!.length < pageSize.value;
      if (isLastPage) {
        pagingController.value.appendLastPage(newItems);
      } else {
        final nextPageKey = pageKey + newItems.length;
        pagingController.value.appendPage(newItems, nextPageKey);
      }
    } catch (error) {
      print(error);
      pagingController.value.error = error;
    }
  }

  Future<bool?>? bookmarkUser(photographerId) async {
    int? response = await UserData().bookmarkUser(photographerId);

    if (response == 200) {
      return true;
    }
    // else {
    // return true;
    // }
  }

  Future<List<SearchedUserModel>?> getInyourAO(String search,
      {int? pageKey}) async {
    List<SearchedUserModel>? searchedList = await SearchData()
        .searchUser(search, pageKey: pageKey, pageSize: pageSize.value);
    allSearchedUsers = searchedList;
    return searchedList;
  }

  @override
  void onInit() {
    pagingController.value.addPageRequestListener((pageKey) {
      getPhotographerForHomeScreen(pageKey, 'Doha, Qatar');
    });
    super.onInit();
  }

  openPhotographerProfile(context, id, searched) {
    PersistentNavBarNavigator.pushNewScreen(context,
        screen: PhotographerProfile(
          fromChat: false,
          id: id,
        ));
  }

  getBookMarkedPhotographers() async {
    isLoading.value = true;
    bookmarkedUsers.value = await UserData().getBookmarkUser();
    isLoading.value = false;
  }

  onSugestionSelected(UserModel suggestion, context) {
    PersistentNavBarNavigator.pushNewScreen(context,
        screen: PhotographerProfile(
          id: suggestion.id!,
          fromChat: false,
        ));
  }

  //get searched photographers bu username retern usermodel list
  Future<List<UserModel>> getPhotographerByUsername(String search) async {
    List<UserModel> searched =
        await SearchData().searchPhotographerUsername(search);
    return searched;
  }
}
