import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/search/widgets/user-lazy-loading.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/search/controller/home_controller.dart';
import 'package:nyoko/search/models/searchedUser.dart';
import 'package:nyoko/search/widgets/user_card.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/search/widgets/search_bar.dart';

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
      body: Container(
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
                  builderDelegate: PagedChildBuilderDelegate<SearchedUserModel>(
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
                        // for (int index = 0;
                        //     index <
                        //         controller
                        //             .pagingController.value.itemList!.length;
                        //     index++)
                        //   UserCard(
                        //     isBookMarked: controller.pagingController.value
                        //         .itemList![index].isBookmarked,
                        //     coverPhoto: controller
                        //             .pagingController
                        //             .value
                        //             .itemList![index]
                        //             .photographer!
                        //             .coverPhoto ??
                        //         "https://picsum.photos/250?image=9",
                        //     profilePhoto: controller.pagingController.value
                        //         .itemList![index].photographer!.profilePhoto,
                        //     onBookmark: () async {
                        //       controller.pagingController.value.itemList![index]
                        //               .isBookmarked =
                        //           await controller.bookmarkUser(controller
                        //               .pagingController
                        //               .value
                        //               .itemList![index]
                        //               .photographer!
                        //               .id);
                        //     },
                        //     name:
                        //         '${'${controller.pagingController.value.itemList![index].photographer!.firstName}'.capitalize} ${'${controller.pagingController.value.itemList![index].photographer!.lastName}'.capitalize}',
                        //     price:
                        //         '${controller.pagingController.value.itemList![index].minPrice}',
                        //     rating: controller
                        //         .pagingController.value.itemList![index].rating
                        //         .toString(),

                        //     // index: index,
                        //   )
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
                            GoRouter.of(context).push(
                              '/photographer-profile/${searched.photographer!.id ?? 0}',
                            );
                          },
                          // child: UserCard(
                          //   isBookMarked: searched.isBookmarked,
                          //   coverPhoto: searched.photographer!.coverPhoto ??
                          //       "https://picsum.photos/250?image=9",
                          //   profilePhoto: searched.photographer!.profilePhoto,
                          //   onBookmark: () async {
                          //     controller.pagingController.value
                          //             .itemList![index].isBookmarked =
                          //         await controller.bookmarkUser(
                          //             searched.photographer!.id!);
                          //   },
                          //   name:
                          //       '${'${searched.photographer!.firstName}'.capitalize} ${'${searched.photographer!.lastName}'.capitalize}',
                          //   price: '${searched.minPrice}',
                          //   rating: searched.rating.toString(),
                          // )
                        ),
                      ],
                    );
                  })),
            )
          ],
        ),
      ));
  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }
}
