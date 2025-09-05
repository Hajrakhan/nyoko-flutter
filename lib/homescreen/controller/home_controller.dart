import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/homescreen/models/map-location-category.dart';
import 'package:nyoko/models/bookmark.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/models/publicportfolio.dart';
import 'package:nyoko/homescreen/models/mapLocation.dart';

class HomeController extends GetxController {
  int pageSize = 5;
  RxBool showMap = true.obs;

  late TabController tabController;
  List<SearchedUserModel>? allSearchedUsers;
  Rx<TextEditingController> searchController = TextEditingController().obs;

  Rx<BookmarkedUserModel> bookmarkedUsers = BookmarkedUserModel().obs;
  RxBool isLoading = false.obs;
  RxList<BookingCatagory> categories = <BookingCatagory>[].obs;
  Rx<BookingCatagory?> selectedCategory = Rx<BookingCatagory?>(null);

  // Public Portfolio Images State
  RxList<PublicPortfolioItem> publicImages = <PublicPortfolioItem>[].obs;
  RxInt publicImagesPage = 1.obs;
  RxBool publicImagesLoading = false.obs;
  RxBool publicImagesHasMore = true.obs;

  // Map Locations State
  RxList<ExploreLocation> mapLocations = <ExploreLocation>[].obs;
  RxList<MapLocationCategory> mapLocationCategories =
      <MapLocationCategory>[].obs;

  RxList<ExploreLocation> mapSearchLocations = <ExploreLocation>[].obs;

  RxBool mapLocationsLoading = false.obs;
  RxBool mapSearchLocationsLoading = false.obs;
  Future<void> fetchPublicImages({bool reset = false}) async {
    if (publicImagesLoading.value) return;
    if (reset) {
      publicImages.clear();
      publicImagesPage.value = 1;
      publicImagesHasMore.value = true;
    }
    if (!publicImagesHasMore.value) return;
    publicImagesLoading.value = true;
    final categoryName = selectedCategory.value?.name;
    final result = await PhotovaultBackend().getPublicPortfolioImages(
      category: categoryName,
      page: publicImagesPage.value,
    );
    if (result != null && result.results.isNotEmpty) {
      publicImages.addAll(result.results);
      publicImagesPage.value++;
      publicImagesHasMore.value = result.next != null;
    } else {
      publicImagesHasMore.value = false;
    }
    publicImagesLoading.value = false;
  }

  fetchLocationAndCategories() async {
    final locationCategories = await SearchData().getAllLocationCategories();
    mapLocationCategories.assignAll(locationCategories);
    fetchMapLocations("", categoryId: "");
  }

  Future<void> fetchMapLocations(String search,
      {required String categoryId}) async {
    mapLocationsLoading.value = true;
    try {
      final locations =
          await SearchData().getAllLocations(search, categoryId: categoryId);
      mapLocations.assignAll(locations);

      // await control\lerMap.setMapStyle(_darkMapStyle);
    } catch (e) {
      mapLocations.clear();
    } finally {
      mapLocationsLoading.value = false;
    }
  }

  Future<void> searchLocation(String search) async {
    mapSearchLocationsLoading.value = true;
    try {
      final locations =
          await SearchData().getAllLocations(search, categoryId: "");
      mapSearchLocations.assignAll(locations);
      // await control\lerMap.setMapStyle(_darkMapStyle);
    } catch (e) {
      mapSearchLocations.clear();
    } finally {
      mapSearchLocationsLoading.value = false;
    }
  }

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
    ever(selectedCategory, (_) {
      fetchPublicImages(reset: true);
    });
    fetchPublicImages(reset: true);
    fetchLocationAndCategories();
    super.onInit();
  }

  getAllCategories() async {
    categories.value = await Bookings().getFilteredCatagories();
    categories.refresh();
  }

  getBookMarkedImages() async {
    isLoading.value = true;
    bookmarkedUsers.value = await UserData().getBookmarkImages();
    isLoading.value = false;
  }

  //get searched photographers bu username retern usermodel list
  Future<List<UserModel>> getPhotographerByUsername(String search) async {
    List<UserModel> searched =
        await SearchData().searchPhotographerUsername(search);
    return searched;
  }
}
