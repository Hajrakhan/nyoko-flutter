import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/widgets/nothing-found.dart';
import 'package:nyoko/homescreen/widgets/search_photographer.dart';
import 'package:nyoko/homescreen/widgets/user-lazy-loading.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';
import 'package:nyoko/homescreen/widgets/photographer_card_app.dart';

class HomeScreenApp extends StatelessWidget {
  HomeScreenApp({super.key});
  HomeController controller = Get.find();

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
                padding: const EdgeInsets.only(bottom: 20),
                child: SearchPhotographer(),
              ),
              Obx(() => Expanded(
                    child: PagedListView<int, SearchedUserModel>(
                        padding: const EdgeInsets.all(0),
                        pagingController: controller.pagingController1.value,
                        builderDelegate:
                            PagedChildBuilderDelegate<SearchedUserModel>(
                                noItemsFoundIndicatorBuilder: (context) {
                          controller.pagingController1.value.refresh();
                          return UserCardLazyLoading.app();
                        }, firstPageProgressIndicatorBuilder: (context) {
                          return UserCardLazyLoading.app();
                        }, firstPageErrorIndicatorBuilder: (context) {
                          return UserCardLazyLoading.app();
                        }, itemBuilder: (context, searched, index) {
                          return GestureDetector(
                              onTap: () => controller.openPhotographerProfile(
                                  context,
                                  searched.photographer!.id,
                                  searched,
                                  false),
                              child: PhotographerCardApp(
                                onBookmark: () async {
                                  bool? isBookmarked =
                                      await controller.bookmarkUser(controller
                                          .pagingController1
                                          .value
                                          .itemList![index]
                                          .photographer!
                                          .id);
                                  if (isBookmarked == true) {
                                    searched.isBookmarked =
                                        !searched.isBookmarked!;
                                    controller.pagingController1.refresh();
                                  }
                                },
                                user: controller
                                    .pagingController1.value.itemList![index],
                              ));
                        })),
                  ))
            ],
          ),
        ));
  }
}
