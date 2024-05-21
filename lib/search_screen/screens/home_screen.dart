import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/lazyloading/user.dart';
import 'package:nyoko/Utils/consts/text_consts/app_strings.dart';
import 'package:nyoko/search_screen/controller/home_controller.dart';
import 'package:nyoko/search_screen/models/searchedUser.dart';
import 'package:nyoko/search_screen/widgets/user_card.dart';
import 'package:nyoko/widgets/search_bar.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    HomeController controller = Get.put(HomeController());

    return Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        body: Container(
          padding: const EdgeInsets.only(
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding,
              top: AlignmentConstants.topPadding),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: searchBar(context,
                    controller: controller.searchController.value,
                    hintText: AppString.searchLocation,
                    inSubmit: (value) async =>
                        controller.searchByLocation(value, context)),
              ),
              Obx(() => Expanded(
                    child: PagedListView<int, SearchedUserModel>(
                        padding: const EdgeInsets.all(0),
                        pagingController: controller.pagingController.value,
                        builderDelegate:
                            PagedChildBuilderDelegate<SearchedUserModel>(
                                firstPageProgressIndicatorBuilder: (context) {
                          return userCardLazyLoading();
                        }, firstPageErrorIndicatorBuilder: (context) {
                          return userCardLazyLoading();
                        }, itemBuilder: (context, searched, index) {
                          return GestureDetector(
                              onTap: () => controller.openPhotographerProfile(
                                  context, searched.photographer!.id, searched),
                              child: UserCard(
                                isBookMarked: controller.pagingController.value
                                    .itemList![index].isBookmarked,
                                coverPhoto: controller
                                        .pagingController
                                        .value
                                        .itemList![index]
                                        .photographer!
                                        .coverPhoto ??
                                    "https://picsum.photos/250?image=9",
                                profilePhoto: controller
                                    .pagingController
                                    .value
                                    .itemList![index]
                                    .photographer!
                                    .profilePhoto,
                                onBookmark: () async {
                                  controller.pagingController.value
                                          .itemList![index].isBookmarked =
                                      await controller.bookmarkUser(controller
                                          .pagingController
                                          .value
                                          .itemList![index]
                                          .photographer!
                                          .id);
                                },
                                name:
                                    '${'${controller.pagingController.value.itemList![index].photographer!.firstName}'.capitalize} ${'${controller.pagingController.value.itemList![index].photographer!.lastName}'.capitalize}',
                                price:
                                    '${controller.pagingController.value.itemList![index].minPrice}',
                                rating: controller.pagingController.value
                                    .itemList![index].rating
                                    .toString(),
                              ));
                        })),
                  ))
            ],
          ),
        ));
  }
}
