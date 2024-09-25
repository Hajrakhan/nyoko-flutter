import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer.dart';
import 'package:nyoko/homescreen/widgets/photographer_card_app.dart';
import 'package:nyoko/homescreen/widgets/photographer_card_web.dart';
import 'package:nyoko/homescreen/widgets/user-lazy-loading.dart';
import 'package:nyoko/settings/widgets/reused-widgets.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

import 'package:shimmer/shimmer.dart';

import '../../auth/widgets/web-resued-widget.dart';

class BookMarkedUserScreen extends StatelessWidget {
  HomeController homeController = Get.find();

  BookMarkedUserScreen({super.key});
  Widget build(BuildContext context) {
    homeController.getBookMarkedPhotographers();
    return Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        extendBody: true,
        body: LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth > 600) {
            // Use a wider layout for larger screens
            return web(context);
          } else {
            // Use a narrower layout for smaller screens
            return app(context);
          }
        }));
  }

  Widget web(context) {
    return Scaffold(
        appBar: MyAppBar(),
        body: Padding(
            padding: EdgeInsets.only(
              top: 20,
              // left: AlignmentConstants.getHorizontalPaddingWeb(context),
              // right: AlignmentConstants.getHorizontalPaddingWeb(context),
            ),
            child: Obx(() => SingleChildScrollView(
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 60, vertical: 20),
                          child: WebReusedWidgets.headingWidget(
                              "Saved Photographers"),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        GridView.builder(
                            shrinkWrap: true,
                            itemCount: homeController.bookmarkedUsers.length,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 60,
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount:
                                  MediaQuery.of(context).size.width > 900
                                      ? 3
                                      : 2, // Adjust the number of items per row
                              mainAxisSpacing: 30.0,
                              crossAxisSpacing: 30.0,
                              childAspectRatio:
                                  447 / 337, // Adjust to control the card size
                            ),
                            itemBuilder: (context, index) {
                              SearchedUserModel searchedUserModel =
                                  SearchedUserModel(
                                minPrice:
                                    "${homeController.bookmarkedUsers[index].currency} ${homeController.bookmarkedUsers[index].price}",
                                isBookmarked: true,
                                photographer: Photographer(
                                    firstName: homeController
                                        .bookmarkedUsers[index]
                                        .bookmarkedUser!
                                        .firstName,
                                    lastName: homeController
                                        .bookmarkedUsers[index]
                                        .bookmarkedUser!
                                        .lastName,
                                    coverPhoto: homeController
                                        .bookmarkedUsers[index]
                                        .bookmarkedUser!
                                        .coverPhoto,
                                    profilePhoto: homeController
                                        .bookmarkedUsers[index]
                                        .bookmarkedUser!
                                        .profilePhoto),
                                rating: double.parse(
                                  homeController.bookmarkedUsers[index].rating!,
                                ),
                              );

                              ;
                              return GestureDetector(
                                  onTap: () =>
                                      homeController.openPhotographerProfile(
                                          context,
                                          searchedUserModel.photographer!.id,
                                          searchedUserModel,
                                          true),
                                  child: PhotographerCardWeb(
                                      onBookmark: () {
                                        homeController.bookmarkUser(
                                            homeController
                                                .bookmarkedUsers[index]
                                                .bookmarkedUser!
                                                .id);
                                        homeController.pagingController1.value
                                            .refresh();
                                        homeController.bookmarkedUsers
                                            .removeAt(index);

                                        homeController.bookmarkedUsers
                                            .refresh();
                                      },
                                      user: searchedUserModel));
                            }),
                      ]),
                ))));
  }

  Widget app(context) {
    return Scaffold(
        appBar: AppBar(
          leading: backButton(context),
        ),
        body: Container(
            padding:
                const EdgeInsets.only(right: 20, left: 20, top: 10, bottom: 0),
            child: SingleChildScrollView(
                child: Obx(() => Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SettingsReusedWidgets.headingCommon(
                              'Saved Photographers'),
                          const SizedBox(height: 20),
                          homeController.isLoading.value == true
                              ? Center(
                                  child: Shimmer.fromColors(
                                    baseColor: Colors.grey,
                                    highlightColor: Colors.white,
                                    child: Column(
                                      children: [
                                        Container(
                                          height: 200,
                                          decoration: const BoxDecoration(
                                            color: Colors.grey,
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(10),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        Container(
                                          height: 200,
                                          decoration: const BoxDecoration(
                                            color: Colors.grey,
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(10),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : homeController.bookmarkedUsers.value.isEmpty
                                  ? Container(
                                      margin: const EdgeInsets.symmetric(
                                          vertical: 10),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 20, vertical: 20),
                                      width: double.infinity,
                                      height: 200,
                                      decoration: BoxDecoration(
                                        color: Colors.black,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            height: 20,
                                          ),
                                          Text('No photographers found',
                                              style: TextStyle(
                                                  color: ColorConsts
                                                      .kHeadingsAndLogosColor,
                                                  fontFamily: 'Poppins',
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 18)),
                                          SizedBox(
                                            height: 10,
                                          ),
                                          Text(
                                              "You don't have any saved photographers",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                  color: ColorConsts
                                                      .kBodyTextColor,
                                                  fontFamily: 'Poppins',
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: 14)),
                                        ],
                                      ),
                                    )
                                  : ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount:
                                          homeController.bookmarkedUsers.length,
                                      itemBuilder: (context, index) {
                                        SearchedUserModel searchedUserModel =
                                            SearchedUserModel(
                                          minPrice:
                                              "${homeController.bookmarkedUsers[index].currency} ${homeController.bookmarkedUsers[index].price}",
                                          isBookmarked: true,
                                          photographer: Photographer(
                                              firstName: homeController
                                                  .bookmarkedUsers[index]
                                                  .bookmarkedUser!
                                                  .firstName,
                                              lastName: homeController
                                                  .bookmarkedUsers[index]
                                                  .bookmarkedUser!
                                                  .lastName,
                                              coverPhoto: homeController
                                                  .bookmarkedUsers[index]
                                                  .bookmarkedUser!
                                                  .coverPhoto,
                                              profilePhoto: homeController
                                                  .bookmarkedUsers[index]
                                                  .bookmarkedUser!
                                                  .profilePhoto),
                                          rating: double.parse(
                                            homeController
                                                .bookmarkedUsers[index].rating!,
                                          ),
                                        );

                                        ;
                                        return GestureDetector(
                                          onTap: () {
                                            PersistentNavBarNavigator
                                                .pushNewScreen(context,
                                                    screen: PhotographerProfile(
                                                        fromChat: false,
                                                        id: homeController
                                                            .bookmarkedUsers[
                                                                index]
                                                            .bookmarkedUser!
                                                            .id!));
                                          },
                                          child: PhotographerCardApp(
                                            user: searchedUserModel,
                                            onBookmark: () {
                                              homeController.bookmarkUser(
                                                  homeController
                                                      .bookmarkedUsers[index]
                                                      .bookmarkedUser!
                                                      .id);
                                              homeController
                                                  .pagingController1.value
                                                  .refresh();
                                              homeController.bookmarkedUsers
                                                  .removeAt(index);

                                              homeController.bookmarkedUsers
                                                  .refresh();
                                            },
                                          ),
                                        );
                                      },
                                    )
                        ])))));
  }
}
