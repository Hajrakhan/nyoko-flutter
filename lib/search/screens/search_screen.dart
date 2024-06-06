import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/search/photogrpaher_profile.dart/photographer.dart';
import 'package:nyoko/search/widgets/user-lazy-loading.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/search/controller/home_controller.dart';
import 'package:nyoko/search/models/searchedUser.dart';
import 'package:nyoko/search/widgets/user_card.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/search/widgets/search_bar.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

class SearchedScreen extends StatefulWidget {
  SearchedScreen({super.key, this.search});
  String? search;
  @override
  _BeerSliverListState createState() => _BeerSliverListState();
}

class _BeerSliverListState extends State<SearchedScreen> {
  static const _pageSize = 17;

  final PagingController<int, SearchedUserModel> _pagingController =
      PagingController(firstPageKey: 0);
  HomeController controller = Get.find();
  @override
  void initState() {
    _pagingController.addPageRequestListener((pageKey) {
      fetchPage(pageKey);
    });
    _pagingController.refresh();

    super.initState();
  }

  Future<void> fetchPage(pageKey) async {
    try {
      final newItems = await SearchData().searchUser(
          controller.searchController.value.text,
          pageKey: pageKey,
          pageSize: 5);
      final isLastPage = newItems.length < _pageSize;
      if (isLastPage) {
        _pagingController.appendLastPage(newItems);
      } else {
        final nextPageKey = pageKey + newItems.length;
        _pagingController.appendPage(newItems, nextPageKey);
      }
    } catch (error) {
      _pagingController.error = error;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
        leading: backButton(context, onPressed: () {
          controller.searchController.value.text = "";
          GoRouter.of(context).pop();
        }),
      ),
      backgroundColor: ColorConsts.kBackgroundColor,
      body: Obx(() => Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                searchBar(
                  context,
                  controller: controller.searchController.value,
                  hintText: controller.searchController.value.text,
                  inSubmit: (value) async {
                    _pagingController.addPageRequestListener((pageKey) {
                      fetchPage(pageKey);
                    });

                    _pagingController.refresh();
                  },
                ),
                const SizedBox(
                  height: 20,
                ),
                Expanded(
                  child: PagedListView<int, SearchedUserModel>(
                      // padding: const EdgeInsets.all(0),
                      pagingController: _pagingController,
                      builderDelegate:
                          PagedChildBuilderDelegate<SearchedUserModel>(
                              noItemsFoundIndicatorBuilder: (context) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('No Photographers found in ${widget.search}',
                                style: AppStyles.bodySemiBold()),
                            Text(AppString.otherPhotographers,
                                style: AppStyles.body(letterSpacing: 1)),
                            const SizedBox(
                              height: 10,
                            ),
                            for (int index = 0;
                                index <
                                    controller.pagingController.value.itemList!
                                        .length;
                                index++)
                              GestureDetector(
                                onTap: () {
                                  PersistentNavBarNavigator.pushNewScreen(
                                      context,
                                      screen: PhotographerProfile(
                                          id: controller
                                              .pagingController
                                              .value
                                              .itemList![index]
                                              .photographer!
                                              .id!));
                                },
                                child: UserCard(
                                    onBookmark: () async {
                                      bool? isBookmarked = await controller
                                          .bookmarkUser(controller
                                              .pagingController
                                              .value
                                              .itemList![index]
                                              .photographer!
                                              .id);
                                      if (isBookmarked == true) {
                                        controller.pagingController.value
                                                .itemList![index].isBookmarked =
                                            !controller.pagingController.value
                                                .itemList![index].isBookmarked!;
                                        controller.pagingController.refresh();
                                      }
                                      setState(() {});
                                    },
                                    user: controller.pagingController.value
                                        .itemList![index]),
                              )

                            // index: index,
                          ],
                        );
                      }, firstPageProgressIndicatorBuilder: (context) {
                        return userCardLazyLoading();
                      }, firstPageErrorIndicatorBuilder: (context) {
                        return userCardLazyLoading();
                      }, itemBuilder: (context, searched, index) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            if (index == 0)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Text(
                                    'Photographers in ${controller.searchController.value.text}',
                                    style: AppStyles.body(letterSpacing: 1)),
                              ),
                            GestureDetector(
                                onTap: () {
                                  PersistentNavBarNavigator.pushNewScreen(
                                      context,
                                      screen: PhotographerProfile(
                                          id: searched.photographer!.id!));
                                  // GoRouter.of(context).push(
                                  //   '/photographer-profile/${searched.photographer!.id ?? 0}',
                                  // );
                                },
                                child: UserCard(
                                    onBookmark: () async {
                                      bool? isBookmarked =
                                          await controller.bookmarkUser(
                                              searched.photographer!.id);
                                      if (isBookmarked == true) {
                                        searched.isBookmarked =
                                            !searched.isBookmarked!;
                                        // _pagingController.refresh();
                                      }
                                      setState(() {});
                                    },
                                    user: _pagingController
                                        .value.itemList![index])),
                          ],
                        );
                      })),
                )
              ],
            ),
          )));
  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }
}
