import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/search/photogrpaher_profile.dart/photographer.dart';
import 'package:nyoko/search/models/searchedUser.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

class HomeController extends GetxController {
  Rx<int> pageSize = 8.obs;

  Rx<PagingController<int, SearchedUserModel>> pagingController1 =
      Rx(PagingController(firstPageKey: 0));
  List<SearchedUserModel>? allSearchedUsers;
  RxList<BookmarkedUserModel> bookmarkedUsers = <BookmarkedUserModel>[].obs;
  RxBool isLoading = false.obs;

  // Future<void> getPhotographerForHomeScreen(
  //     int pageKey, String searchLocation) async {
  //   try {
  //     List<SearchedUserModel>? newItems = await SearchData().searchUser(
  //         searchLocation,
  //         pageKey: pageKey,
  //         pageSize: pageSize.value);

  //     List<SearchedUserModel> filteredNewItems;
  //     if (pagingController.value.itemList != null) {
  //       filteredNewItems = newItems!.where((newItem) {
  //         return !pagingController.value.itemList!.any((currentItem) =>
  //             currentItem.photographer!.id == newItem.photographer!.id);
  //       }).toList();
  //     } else {
  //       filteredNewItems = newItems!;
  //     }

  //     final isLastPage = newItems.length < pageSize.value;
  //     if (isLastPage) {
  //       pagingController.value.appendLastPage(newItems);
  //     } else {
  //       final nextPageKey = pageKey + newItems.length;
  //       pagingController.value.appendPage(newItems, nextPageKey);
  //     }
  //   } catch (error) {
  //     print(error);
  //     pagingController.value.error = error;
  //   }
  // }

  Future<bool?>? bookmarkUser(photographerId) async {
    int? response = await UserData().bookmarkUser(photographerId);

    if (response == 200) {
      return true;
    }
    // else {
    // return true;
    // }
  }

  @override
  void onInit() {
    print('here');
    pagingController1.value.addPageRequestListener((pageKey) {
      getPaginatedPhotographers(
        pageKey,
      );
    });

    // print(pagingController.value.itemList);
    // pagingController.value.addPageRequestListener((pageKey) {
    //   getPhotographerForHomeScreen(pageKey, 'Doha, Qatar');
    // });
    super.onInit();
  }

  Future<void> getPaginatedPhotographers(int pageKey) async {
    try {
      List<SearchedUserModel> newItems = await SearchData().searchUser(
          'Doha, Qatar',
          pageKey: pageKey,
          pageSize: pageSize.value);
      List<SearchedUserModel> filteredNewItems;
      if (pagingController1.value.itemList != null) {
        print('hi');
        filteredNewItems = newItems.where((newItem) {
          return !pagingController1.value.itemList!.any((currentItem) =>
              currentItem.photographer!.id == newItem.photographer!.id);
        }).toList();
      } else {
        filteredNewItems = newItems;
      }

      final isLastPage = newItems.length < pageSize.value;
      if (isLastPage) {
        pagingController1.value.appendLastPage(filteredNewItems);
      } else {
        final nextPageKey = pageKey + filteredNewItems.length;
        pagingController1.value.appendPage(filteredNewItems, nextPageKey);
      }
    } catch (error) {
      pagingController1.value.error = error;
    }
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
