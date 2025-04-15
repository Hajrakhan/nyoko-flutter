import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/homescreen/widgets/search_photographer.dart';
import 'package:nyoko/homescreen/widgets/user-lazy-loading.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';
import 'package:nyoko/homescreen/widgets/photographer_card_app.dart';
import 'package:nyoko/splash/auth_controller.dart';

class HomeScreenApp extends StatefulWidget {
  HomeScreenApp({super.key});

  @override
  State<HomeScreenApp> createState() => _HomeScreenAppState();
}

class _HomeScreenAppState extends State<HomeScreenApp> {
  final HomeController controller = Get.put(HomeController());
  int pageSize = 5;

  PagingController<int, SearchedUserModel> pagingController1 =
      PagingController(firstPageKey: 0);

  Future<void> getPaginatedPhotographers(int pageKey) async {
    try {
      print(Get.find<AuthController>().isLoggedIn);

      List<SearchedUserModel> newItems = await SearchData().searchUser(
        'Qatar',
        pageKey: pageKey,
        pageSize: pageSize,
      );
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
    super.initState();
    pagingController1.addPageRequestListener((pageKey) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (ModalRoute.of(context)?.isCurrent ?? false) {
          getPaginatedPhotographers(pageKey);
        }
      });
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
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: SearchPhotographer(
                  isWeb: false,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  "Photographers in Qatar",
                  style: AppStyles.bodyBold(),
                ),
              ),
              Expanded(
                child: PagedListView<int, SearchedUserModel>(
                    padding: const EdgeInsets.all(0),
                    pagingController: pagingController1,
                    builderDelegate:
                        PagedChildBuilderDelegate<SearchedUserModel>(
                            noItemsFoundIndicatorBuilder: (context) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("No Photographers Found!",
                              style: AppStyles.bodySemiBold(
                                color: ColorConsts.kHeadingsAndLogosColor,
                              )),
                        ],
                      );
                    }, firstPageProgressIndicatorBuilder: (context) {
                      return UserCardLazyLoading.app();
                    }, firstPageErrorIndicatorBuilder: (context) {
                      return UserCardLazyLoading.app();
                    }, itemBuilder: (context, searched, index) {
                      return GestureDetector(
                          onTap: () async => {
                                GoRouter.of(context).go(
                                    '/${AppRoutes.homeScreen}/photographer-profile/${encodeBookingId(searched.photographer!.id.toString())}',
                                    extra: {"fromChat": false}),
                              },
                          child: PhotographerCardApp(
                            onBookmark: () async {
                              if (Get.find<AuthController>().isLoggedIn.value) {
                                bool? isBookmarked = await controller
                                    .bookmarkUser(pagingController1.value
                                        .itemList![index].photographer!.id);
                                if (isBookmarked == true) {
                                  setState(() {
                                    pagingController1.value.itemList![index]
                                        .isBookmarked = !searched.isBookmarked!;
                                  });
                                }
                              } else {
                                GoRouter.of(context)
                                    .go('/${AppRoutes.loginScreen}');
                              }
                            },
                            user: pagingController1.itemList![index],
                          ));
                    })),
              ),
              AlignmentConstants().bottomPaddingConst(context)
            ],
          ),
        ));
  }
}
