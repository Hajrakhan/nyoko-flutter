import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/admin/admin-controlller.dart';
import 'package:nyoko/admin/model.dart';
import 'package:nyoko/homescreen/widgets/photographer_card_web.dart';
import 'package:nyoko/notifications/widgets/nothing-found.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:shimmer/shimmer.dart';

class AdminHomeScreenWeb extends StatelessWidget {
  AdminControlller adminControlller = Get.put(AdminControlller());
  final yourScrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    adminControlller.getApprovalRequest();

    return Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        appBar: MyAppBar(),
        body: Center(
          child: Obx(() => Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Container(
                    //   height: MediaQuery.of(context).size.height * 0.12,
                    //   alignment: Alignment.center,
                    //   width: MediaQuery.of(context).size.width * 0.5,
                    //   child: SearchPhotographer(
                    //     isWeb: true,
                    //   ),
                    // ),
                    adminControlller.isLoading.value == true
                        ? loading()
                        : photographersList(context),
                  ])),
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

  Widget photographersList(context) {
    return adminControlller.aprovalRequests.value.results!.isEmpty
        ? nothingFound("sasa", true, context)
        : GridView.builder(
            // shrinkWrap: true,
            controller: yourScrollController,
            itemCount: adminControlller.aprovalRequests.value.results!.length,
            padding: const EdgeInsets.symmetric(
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
            itemBuilder: (context, index) {
              Data data =
                  adminControlller.aprovalRequests.value.results![index];
              return GestureDetector(
                  onTap: () {
                    //   String userId = encodeBookingId(
                    //       homeController
                    //           .bookmarkedUsers[index]
                    //           .bookmarkedUser!
                    //           .id
                    //           .toString());
                    //   final currentPath = GoRouter.of(context)
                    //       .routerDelegate
                    //       .currentConfiguration
                    //       .fullPath
                    //       .replaceFirst(':id', userId);
                    //   GoRouter.of(context).go(
                    //     '$currentPath/${AppRoutes.photographerProfileScreen}/$userId',
                    //     extra: {"fromChat": false},
                    //   );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: ColorConsts.kBackgroundColor,
                      borderRadius: BorderRadius.circular(
                          AlignmentConstants.borderRadius),
                    ),
                    child: Stack(
                      children: [
                        // Cover Image
                        Positioned.fill(
                          bottom: 48,
                          child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                  AlignmentConstants.borderRadius),
                              child: data.user!.coverPhoto == null
                                  ? const SizedBox()
                                  : imageLoader(data!.user!.coverPhoto!)),
                        ),
                        // Circular Photographer Image
                        Positioned(
                          left: 10.0,
                          bottom: 0,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              CircleAvatar(
                                radius: 35.0,
                                backgroundImage: NetworkImage(
                                  data!.user!
                                      .profilePhoto!, // Example photographer image URL
                                ),
                              ),
                              const SizedBox(width: 10.0),
                              Container(
                                padding: EdgeInsets.only(left: 10),
                                constraints: BoxConstraints(
                                    maxWidth:
                                        MediaQuery.of(context).size.width *
                                            0.2),
                                child: FittedBox(
                                    fit: BoxFit
                                        .scaleDown, // Scale down if needed
                                    alignment: Alignment.centerLeft,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                              '${'${data.user!.firstName}'.capitalize} ${'${data.user!.lastName}'.capitalize}',
                                              style: WebStyles.h7bold()),
                                        ),
                                        Text('Portrait',
                                            style: WebStyles.h10()),
                                      ],
                                    )),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ));
            });
  }

  // Widget photographerTab(context) => Obx(() => Container(
  //   width: MediaQuery.of(context).size.width,
  //   height: MediaQuery.of(context).size.height * 0.75,
  //   child: RawScrollbar(
  //     thumbColor: ColorConsts.kCardsColor,
  //     radius: const Radius.circular(20),
  //     thumbVisibility: true,
  //     controller: yourScrollController,
  //     thickness: 10,
  //     trackVisibility: true,
  //     child: PagedGridView<int, SearchedUserModel>(
  //         pagingController: pagingController1.value,
  //         scrollController: yourScrollController,
  //         padding: const EdgeInsets.symmetric(
  //           vertical: 10.0,
  //           horizontal: 60,
  //         ),
  //         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
  //           crossAxisCount: MediaQuery.of(context).size.width > 900
  //               ? 3
  //               : 2, // Adjust the number of items per row
  //           mainAxisSpacing: 30.0,
  //           crossAxisSpacing: 30.0,
  //           childAspectRatio: 447 / 337, // Adjust to control the card size
  //         ),
  //         builderDelegate: PagedChildBuilderDelegate<SearchedUserModel>(
  //             noItemsFoundIndicatorBuilder: (context) {
  //           pagingController1.value.refresh();
  //           return UserCardLazyLoading.web(context);
  //         }, firstPageProgressIndicatorBuilder: (context) {
  //           return UserCardLazyLoading.web(context);
  //         }, firstPageErrorIndicatorBuilder: (context) {
  //           return UserCardLazyLoading.web(context);
  //         }, itemBuilder: (context, searched, index) {
  //           return GestureDetector(
  //               onTap: () {
  //                 GoRouter.of(context).go(
  //                     '/${AppRoutes.homeScreen}/photographer-Profile/${encodeBookingId(searched.photographer!.id.toString())}',
  //                     extra: {"fromChat": false});
  //               },
  //               child: PhotographerCardWeb(
  //                 onBookmark: () async {
  //                   if (Get.find<AuthController>().isLoggedIn.value) {
  //                     bool? isBookmarked = await controller.bookmarkUser(
  //                         pagingController1
  //                             .value.itemList![index].photographer!.id);
  //                     if (isBookmarked == true) {
  //                       searched.isBookmarked = !searched.isBookmarked!;
  //                       pagingController1.refresh();
  //                     }
  //                   } else {
  //                     GoRouter.of(context).go('/${AppRoutes.loginScreen}');
  //                   }
  //                 },
  //                 user: pagingController1.value.itemList![index],
  //               ));
  //         })),
  //   ),
  // ));
}
