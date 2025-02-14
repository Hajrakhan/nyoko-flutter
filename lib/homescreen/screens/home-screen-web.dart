import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/homescreen/widgets/photographer_card_web.dart';
import 'package:nyoko/homescreen/widgets/search_photographer.dart';
import 'package:nyoko/homescreen/widgets/user-lazy-loading.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreenWeb extends StatefulWidget {
  HomeScreenWeb({super.key});

  @override
  State<HomeScreenWeb> createState() => _HomeScreenWebState();
}

class _HomeScreenWebState extends State<HomeScreenWeb> {
  HomeController controller = Get.put(HomeController());
  int pageSize = 5;

  Rx<PagingController<int, SearchedUserModel>> pagingController1 =
      Rx(PagingController(firstPageKey: 0));
  final yourScrollController = ScrollController();

  @override
  void initState() {
    pagingController1.value.addPageRequestListener((pageKey) {
      getPaginatedPhotographers(
        pageKey,
      );
    });
    super.initState();
  }

  Future<void> getPaginatedPhotographers(int pageKey) async {
    try {
      List<SearchedUserModel> newItems = await SearchData().searchUser(
        'Qatar',
        pageKey: pageKey,
        pageSize: pageSize,
      );
      List<SearchedUserModel> filteredNewItems = newItems;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        appBar: MyAppBar(),
        body: Center(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  height: MediaQuery.of(context).size.height * 0.12,
                  alignment: Alignment.center,
                  width: MediaQuery.of(context).size.width * 0.5,
                  child: SearchPhotographer(
                    isWeb: true,
                  ),
                ),

                photographerTab(context),
                // Obx(() => controller.catagories.isEmpty
                //     ? loading()
                //     : Expanded(
                //         flex: 9,
                //         child: ContainedTabBarView(
                //           tabs: [
                //             Tab(
                //               child: Container(
                //                 constraints: const BoxConstraints(
                //                   minWidth: 80,
                //                 ),
                //                 child: const Text(
                //                   "All",
                //                   textAlign: TextAlign.center,
                //                 ),
                //               ),
                //             ),
                //             ...controller.catagories.map((category) {
                //               return Expanded(
                //                   child: Tab(
                //                       child: Padding(
                //                 padding:
                //                     const EdgeInsets.symmetric(horizontal: 28.0),
                //                 child: Text(category.name),
                //               )));
                //             }).toList(),
                //           ],
                //           tabBarProperties: TabBarPropertiesGet.web(context),
                //           tabBarViewProperties: const TabBarViewProperties(
                //             physics: NeverScrollableScrollPhysics(),
                //           ),
                //           views: [
                //             photographerTab(context),
                //             ...controller.catagories
                //                 .map((category) => photographerTab(context))
                //                 .toList(),
                //           ],
                //         ),

                //       ))
              ]),
        ));
  }

  Widget loading() {
    return Shimmer.fromColors(
        baseColor: ColorConsts.kBackgroundColor,
        highlightColor: ColorConsts.kCardsColor,
        child: Container(
            margin: const EdgeInsets.symmetric(
              vertical: AlignmentConstants.spaceBetweenCards,
            ),
            height: 40,
            width: double.infinity,
            decoration: BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius:
                  BorderRadius.circular(AlignmentConstants.borderRadius),
            )));
  }

  Widget photographerTab(context) => Obx(() => Expanded(
        child: Container(
          width: MediaQuery.of(context).size.width,
          child: RawScrollbar(
            thumbColor: ColorConsts.kCardsColor,
            radius: const Radius.circular(20),
            thumbVisibility: true,
            controller: yourScrollController,
            thickness: 10,
            trackVisibility: true,
            child: PagedGridView<int, SearchedUserModel>(
                pagingController: pagingController1.value,
                scrollController: yourScrollController,
                padding: const EdgeInsets.symmetric(
                  vertical: 10.0,
                  horizontal: 60,
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: MediaQuery.of(context).size.width > 900
                      ? 3
                      : 2, // Adjust the number of items per row
                  mainAxisSpacing: 30.0,
                  crossAxisSpacing: 30.0,
                  childAspectRatio:
                      447 / 337, // Adjust to control the card size
                ),
                builderDelegate: PagedChildBuilderDelegate<SearchedUserModel>(
                    noItemsFoundIndicatorBuilder: (context) {
                  return SizedBox(
                    width: MediaQuery.of(context).size.width,
                    child: Container(
                      alignment: Alignment.center,
                      child: Text(
                        "No Photographers Found!",
                        style: AppStyles.bodySemiBold(
                          color: ColorConsts.kHeadingsAndLogosColor,
                        ),
                      ),
                    ),
                  );
                }, firstPageProgressIndicatorBuilder: (context) {
                  return UserCardLazyLoading.web(context);
                }, firstPageErrorIndicatorBuilder: (context) {
                  return UserCardLazyLoading.web(context);
                }, itemBuilder: (context, searched, index) {
                  return GestureDetector(
                      onTap: () {
                        GoRouter.of(context).go(
                            '/${AppRoutes.homeScreen}/photographer-Profile/${encodeBookingId(searched.photographer!.id.toString())}',
                            extra: {"fromChat": false});
                      },
                      child: PhotographerCardWeb(
                        onBookmark: () async {
                          if (Get.find<AuthController>().isLoggedIn.value) {
                            bool? isBookmarked = await controller.bookmarkUser(
                                pagingController1
                                    .value.itemList![index].photographer!.id);
                            if (isBookmarked == true) {
                              searched.isBookmarked = !searched.isBookmarked!;
                              pagingController1.refresh();
                            }
                          } else {
                            GoRouter.of(context)
                                .go('/${AppRoutes.loginScreen}');
                          }
                        },
                        user: pagingController1.value.itemList![index],
                      ));
                })),
          ),
        ),
      ));
}
