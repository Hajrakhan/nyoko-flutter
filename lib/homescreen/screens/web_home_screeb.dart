import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/homescreen/widgets/photographer_card_web.dart';
import 'package:nyoko/homescreen/widgets/search_photographer.dart';
import 'package:nyoko/homescreen/widgets/user-lazy-loading.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreenWeb extends StatefulWidget {
  HomeScreenWeb({super.key});

  @override
  State<HomeScreenWeb> createState() => _HomeScreenWebState();
}

class _HomeScreenWebState extends State<HomeScreenWeb> {
  HomeController controller = Get.find();

  final yourScrollController = ScrollController();

  @override
  void initState() {
    controller.pagingController1.value.refresh();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        appBar: MyAppBar(),
        body: Center(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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

  Widget photographerTab(context) => Obx(() => Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height * 0.75,
        child: RawScrollbar(
          thumbColor: ColorConsts.kCardsColor,
          radius: const Radius.circular(20),
          thumbVisibility: true,
          controller: yourScrollController,
          thickness: 10,
          trackVisibility: true,
          child: PagedGridView<int, SearchedUserModel>(
              pagingController: controller.pagingController1.value,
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
                childAspectRatio: 447 / 337, // Adjust to control the card size
              ),
              builderDelegate: PagedChildBuilderDelegate<SearchedUserModel>(
                  noItemsFoundIndicatorBuilder: (context) {
                controller.pagingController1.value.refresh();
                return UserCardLazyLoading.web(context);
              }, firstPageProgressIndicatorBuilder: (context) {
                return UserCardLazyLoading.web(context);
              }, firstPageErrorIndicatorBuilder: (context) {
                return UserCardLazyLoading.web(context);
              }, itemBuilder: (context, searched, index) {
                return GestureDetector(
                    onTap: () => controller.openPhotographerProfile(
                        context, searched.photographer!.id, true),
                    child: PhotographerCardWeb(
                      onBookmark: () async {
                        bool? isBookmarked = await controller.bookmarkUser(
                            controller.pagingController1.value.itemList![index]
                                .photographer!.id);
                        if (isBookmarked == true) {
                          searched.isBookmarked = !searched.isBookmarked!;
                          controller.pagingController1.refresh();
                        }
                      },
                      user: controller.pagingController1.value.itemList![index],
                    ));
              })),
        ),
      ));
}
