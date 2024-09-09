import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer_web.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

class HomeController extends GetxController {
  int pageSize = 5;

  Rx<PagingController<int, SearchedUserModel>> pagingController1 =
      Rx(PagingController(firstPageKey: 0));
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
  }

  @override
  void onInit() {
    print('here');
    getAllCatagories();
    pagingController1.value.addPageRequestListener((pageKey) {
      getPaginatedPhotographers(
        pageKey,
      );
    });
    super.onInit();
  }

  void reinitializePagingController() {
    pagingController1.value.itemList = null;
    pagingController1.value.dispose();
    getAllCatagories();

    pagingController1.value = PagingController(firstPageKey: 0);
    pagingController1.value.addPageRequestListener((pageKey) {
      getPaginatedPhotographers(
        pageKey,
      );
    });
  }

  getAllCatagories() async {
    catagories.value = await Bookings().getCatagories();

    catagories.refresh();
  }

  Future<void> getPaginatedPhotographers(int pageKey) async {
    try {
      List<SearchedUserModel> newItems = await SearchData()
          .searchUser('Doha, Qatar', pageKey: pageKey, pageSize: pageSize);
      List<SearchedUserModel> filteredNewItems = newItems;
      if (pagingController1.value.itemList != null) {
        filteredNewItems = newItems.where((newItem) {
          return !pagingController1.value.itemList!.any((currentItem) =>
              currentItem.photographer!.id == newItem.photographer!.id);
        }).toList();
        print("filteredNewItems.length ${filteredNewItems.length}");
      } else {
        filteredNewItems = newItems;
      }

      final isLastPage = filteredNewItems.length < pageSize;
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

  openPhotographerProfile(context, id, searched, bool? isWeb) {
    if (isWeb == true) {
      PhotographerController profileController =
          Get.put(PhotographerController());
      profileController.getPhotographerProfileById(id);
      GoRouter.of(context).push('/photographerProfileWeb/${id}/${false}');
      // Navigator.of(context).push(MaterialPageRoute(builder: (context) {
      //   return PhotographerProfileWeb(
      //     fromChat: false,
      //     id: id,
      //   );
      // }));
    } else {
      PersistentNavBarNavigator.pushNewScreen(context,
          screen: PhotographerProfile(
            fromChat: false,
            id: id,
          ));
    }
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
