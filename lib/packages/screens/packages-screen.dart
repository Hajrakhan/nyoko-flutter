import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/screens/view-package.dart';
import 'package:nyoko/packages/widgets/createpackagebtn.dart';
import 'package:nyoko/settings/profile/controller/porfolio_controller.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shimmer/shimmer.dart';

import 'create-package.dart';

class PackagesScreen extends StatelessWidget {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);
  PackagesController packagesController = Get.find();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(
            top: 30,
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                    icon: const Icon(Icons.arrow_back_ios),
                    iconSize: 20,
                    color: const Color.fromRGBO(213, 211, 212, 1),
                    onPressed: () {
                      Navigator.of(context).pop();
                    }),
                ReusedWidgets.topBar(title: 'Packages'),
              ],
            ),
            const SizedBox(
              height: 20,
            ),
            Expanded(
                flex: 9,
                child: SmartRefresher(
                  controller: _refreshController,
                  enablePullDown: true,
                  onRefresh: () async {
                    packagesController.getPackages();
                    _refreshController.refreshCompleted();
                  },
                  child: Obx(() => SingleChildScrollView(
                      child: packagesController.isLoading.value == true
                          ?
                          //show button to create package
                          Shimmer.fromColors(
                              baseColor: ColorConsts.kCardsColor,
                              highlightColor: Colors.grey[100]!,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 20),
                                child: Column(
                                  children: [
                                    shimmerPackageCard(context),
                                    shimmerPackageCard(context),
                                    shimmerPackageCard(context),
                                  ],
                                ),
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: packagesController.packages.length + 1,
                              padding: EdgeInsets.zero,
                              itemBuilder: (context, index) {
                                if (index == 0) {
                                  if (packagesController.packages.length >= 4) {
                                    return Container();
                                  } else if (packagesController
                                          .packages.length <
                                      4) {
                                    return createpkgButton(context, () {
                                      PortfolioController portfolioController =
                                          Get.find();
                                      portfolioController.getPortfolioBe();
                                      packagesController.resetControllers();
                                      PersistentNavBarNavigator.pushNewScreen(
                                          context,
                                          screen: CreatePkgWidget());
                                    });
                                  }
                                }
                                return packageCard(
                                  id: packagesController
                                      .packages[index - 1].bookingItem!.id!,
                                  title:
                                      '${packagesController.packages[index - 1].bookingItem!.name}',
                                  price:
                                      ' ${packagesController.packages[index - 1].bookingItem!.price}',
                                  image:
                                      '${packagesController.packages[index - 1].bookingItem!.coverImage}',
                                  location:
                                      '${packagesController.packages[index - 1].location?.first.address}',
                                  category:
                                      '${packagesController.packages[index - 1].catagory?.name}',
                                  onPressed: () async {
                                    PersistentNavBarNavigator.pushNewScreen(
                                        context,
                                        screen: ViewPackage(index: index - 1));
                                    //   await GoRouter.of(context).push(
                                    //       '/${AppRoutes.viewPackageScreen}',
                                    //       extra: packagesController
                                    //           .packages[index - 1]);
                                  },
                                );
                              },
                            ))),
                )),
          ],
        ),
      ),
    );
  }

  Widget shimmerPackageCard(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: ColorConsts.kCardsColor,
      highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
      direction: ShimmerDirection.ltr,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(
            vertical: AlignmentConstants.spaceBetweenCards),
        decoration: BoxDecoration(
          color: ColorConsts.kCardsColor.withOpacity(0.5),
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
                color: ColorConsts.kCardsColor.withOpacity(0.5),
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            for (int i = 0; i < 2; i++)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      height: 20,
                      width: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                            AlignmentConstants.borderRadius),
                        color: ColorConsts.kCardsColor.withOpacity(0.5),
                      ),
                    ),
                    Container(
                      height: 20,
                      width: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                            AlignmentConstants.borderRadius),
                        color: ColorConsts.kCardsColor.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(
              height: 10,
            ),
          ],
        ),
      ),
    );
  }

  Widget packageCard(
      {required String title,
      required String category,
      required String price,
      required String image,
      required String location,
      required Function() onPressed,
      required int id}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        margin: const EdgeInsets.symmetric(
            vertical: AlignmentConstants.spaceBetweenCards),
        decoration: BoxDecoration(
            color: ColorConsts.kCardsColor,
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'packageImage$image$id',
              child: CachedNetworkImage(
                imageUrl: image,
                imageBuilder: (context, imageProvider) => Container(
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(7),
                      topRight: Radius.circular(7),
                    ),
                    image: DecorationImage(
                      image: imageProvider,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                placeholder: (context, url) => Center(
                  child: Shimmer.fromColors(
                    baseColor: Colors.black,
                    highlightColor: Colors.grey,
                    child: const SizedBox(
                      height: 200,
                      child: Icon(
                        Icons.image,
                        size: 50,
                      ),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      title.capitalize!,
                      style: const TextStyle(
                        color: ColorConsts.kHeadingsAndLogosColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        fontFamily: kFontFamily,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 150,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 17,
                        color: ColorConsts.kCancelButtonColor,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        location.length > 10
                            ? '${location.substring(0, 10)}...'
                            : location,
                        style: const TextStyle(
                            color: ColorConsts.kBodyTextColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFamily: kFontFamily,
                            overflow: TextOverflow.ellipsis),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                )
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                    flex: 4,
                    child: Text(
                      category.capitalize!,
                      style: const TextStyle(
                        color: ColorConsts.kBodyTextColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        fontFamily: kFontFamily,
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Text(
                    price.replaceAllMapped(
                      RegExp(r'QAR(\d+)'),
                      (match) => 'QAR ${match.group(1)}',
                    ),
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: kFontFamily,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
