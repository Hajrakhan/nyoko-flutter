import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/notifications/widgets/nothing-found.dart';
import 'package:nyoko/search/widgets/user-lazy-loading.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/search/controller/home_controller.dart';
import 'package:nyoko/search/models/searchedUser.dart';
import 'package:nyoko/search/widgets/user_card.dart';
import 'package:nyoko/search/widgets/search_bar.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});
  HomeController controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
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
                                noItemsFoundIndicatorBuilder: (context) {
                          controller.pagingController.refresh();
                          return nothingFound("No photographers Found");
                        }, firstPageProgressIndicatorBuilder: (context) {
                          return userCardLazyLoading();
                        }, firstPageErrorIndicatorBuilder: (context) {
                          return userCardLazyLoading();
                        }, itemBuilder: (context, searched, index) {
                          return GestureDetector(
                              onTap: () => controller.openPhotographerProfile(
                                  context, searched.photographer!.id, searched),
                              child: UserCard(
                                onBookmark: () async {
                                  bool? isBookmarked =
                                      await controller.bookmarkUser(controller
                                          .pagingController
                                          .value
                                          .itemList![index]
                                          .photographer!
                                          .id);
                                  if (isBookmarked == true) {
                                    searched.isBookmarked =
                                        !searched.isBookmarked!;
                                    controller.pagingController.refresh();
                                  }
                                },
                                user: controller
                                    .pagingController.value.itemList![index],
                              ));
                        })),
                  ))
            ],
          ),
        ));
  }
}
