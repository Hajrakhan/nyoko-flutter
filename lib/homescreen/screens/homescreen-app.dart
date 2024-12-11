import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer.dart';
import 'package:nyoko/homescreen/widgets/search_photographer.dart';
import 'package:nyoko/homescreen/widgets/user-lazy-loading.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';
import 'package:nyoko/homescreen/widgets/photographer_card_app.dart';

class HomeScreenApp extends StatefulWidget {
  HomeScreenApp({super.key});

  @override
  State<HomeScreenApp> createState() => _HomeScreenAppState();
}

class _HomeScreenAppState extends State<HomeScreenApp> {
  HomeController controller = Get.put(HomeController());
  int pageSize = 5;

  PagingController<int, SearchedUserModel> pagingController1 =
      PagingController(firstPageKey: 0);

  Future<void> getPaginatedPhotographers(int pageKey) async {
    try {
      List<SearchedUserModel> newItems = await SearchData()
          .searchUser('Qatar', pageKey: pageKey, pageSize: pageSize);
      List<SearchedUserModel> filteredNewItems = newItems;

      final isLastPage = filteredNewItems.length < pageSize;
      if (isLastPage) {
        pagingController1.appendLastPage(filteredNewItems);
      } else {
        final nextPageKey = pageKey + filteredNewItems.length;
        pagingController1.appendPage(filteredNewItems, nextPageKey);
      }
    } catch (error) {
      pagingController1.error = error;
    }
  }

  @override
  void initState() {
    pagingController1.addPageRequestListener((pageKey) {
      getPaginatedPhotographers(
        pageKey,
      );
    });
  }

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
                child: SearchPhotographer(
                  isWeb: false,
                ),
              ),
              Expanded(
                child: PagedListView<int, SearchedUserModel>(
                    padding: const EdgeInsets.all(0),
                    pagingController: pagingController1,
                    builderDelegate:
                        PagedChildBuilderDelegate<SearchedUserModel>(
                            noItemsFoundIndicatorBuilder: (context) {
                      pagingController1.refresh();
                      return UserCardLazyLoading.app();
                    }, firstPageProgressIndicatorBuilder: (context) {
                      return UserCardLazyLoading.app();
                    }, firstPageErrorIndicatorBuilder: (context) {
                      return UserCardLazyLoading.app();
                    }, itemBuilder: (context, searched, index) {
                      return GestureDetector(
                          onTap: () async => {
                                GoRouter.of(context).go(
                                    '/${AppRoutes.homeScreen}/photographer-Profile/${searched.photographer!.id}',
                                    extra: {"fromChat": false}),
                                // await Navigator.of(context).push(
                                //     MaterialPageRoute(
                                //         builder: (context) =>
                                //             PhotographerScreen(
                                //                 fromChat: false,
                                //                 id: searched
                                //                     .photographer!.id!))),
                                pagingController1.refresh()
                              },
                          child: PhotographerCardApp(
                            onBookmark: () async {
                              bool? isBookmarked = await controller
                                  .bookmarkUser(pagingController1
                                      .value.itemList![index].photographer!.id);
                              if (isBookmarked == true) {
                                setState(() {
                                  pagingController1.value.itemList![index]
                                      .isBookmarked = !searched.isBookmarked!;
                                });
                              }
                            },
                            user: pagingController1.itemList![index],
                          ));
                    })),
              )
            ],
          ),
        ));
  }
}
