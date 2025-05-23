import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/screens/package-detail/view-package.dart';
import 'package:nyoko/packages/widgets/reused-widgets.dart';
import 'package:nyoko/settings/profile/controller/porfolio_controller.dart';

import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shimmer/shimmer.dart';

import 'create-package.dart';

class PackagesScreen extends StatelessWidget {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);

  int packagesLimit = 10;

  @override
  Widget build(BuildContext context) {
    PackagesController packagesController = Get.put(PackagesController());
    packagesController.getPackages();

    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return web(context);
      } else {
        return app(context);
      }
    });
  }

  Widget web(context) {
    PackagesController packagesController = Get.find();
    var size = MediaQuery.of(context).size;
    final yourScrollController = ScrollController();

    double itemHeight = 400;
    final double itemWidth = (size.width * 0.64) / 2;
    return Scaffold(
        appBar: MyAppBar(),
        body: RawScrollbar(
            thumbColor: ColorConsts.kCardsColor,
            radius: const Radius.circular(20),
            thumbVisibility: true,
            controller: yourScrollController,
            thickness: 10,
            trackVisibility: true,
            child: Padding(
              padding: EdgeInsets.only(
                  top: 30,
                  bottom: 30,
                  left: AlignmentConstants.getHorizontalPaddingWeb(context),
                  right: AlignmentConstants.getHorizontalPaddingWeb(context)),
              child: SingleChildScrollView(
                controller: yourScrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WebReusedWidgets.headingWidget("Packages"),
                    const SizedBox(
                      height: 30,
                    ),
                    FutureBuilder(
                        future: packagesController.getPackages(),
                        builder: (context, snapshot) {
                          return Obx(
                            () => packagesController.isLoading.value == true
                                ? Shimmer.fromColors(
                                    baseColor: ColorConsts.kCardsColor,
                                    highlightColor: Colors.grey[100]!,
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 20),
                                      width: MediaQuery.of(context).size.width *
                                          0.8,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Container(
                                                height: 300,
                                                child: shimmerPackageCard(
                                                    context)),
                                          ),
                                          const SizedBox(
                                            width: 20,
                                          ),
                                          Expanded(
                                            child: Container(
                                                height: 300,
                                                child: shimmerPackageCard(
                                                    context)),
                                          ),
                                          const SizedBox(
                                            width: 20,
                                          ),
                                          Expanded(
                                            child: Container(
                                                height: 300,
                                                child: shimmerPackageCard(
                                                    context)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : GridView.builder(
                                    shrinkWrap: true,
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: MediaQuery.of(context)
                                                  .size
                                                  .width >
                                              900
                                          ? 3
                                          : 2, // Adjust the number of items per row
                                      mainAxisSpacing: 40.0,
                                      crossAxisSpacing: 40.0,
                                      childAspectRatio:
                                          (itemWidth / itemHeight),
                                    ),
                                    itemCount: packagesController
                                                .packages.length >=
                                            packagesLimit
                                        ? packagesController.packages.length
                                        : packagesController.packages.length +
                                            1,
                                    padding: EdgeInsets.zero,
                                    itemBuilder: (context, index) {
                                      if (index == 0 &&
                                          packagesController.packages.length <
                                              packagesLimit) {
                                        return GestureDetector(
                                          onTap: () {
                                            PortfolioController
                                                portfolioController =
                                                Get.find();
                                            portfolioController
                                                .getPortfolioBe();
                                            packagesController
                                                .resetControllers();
                                            createPkgWeb(context);
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: ColorConsts.kCardsColor,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      AlignmentConstants
                                                          .borderRadius),
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                SvgPicture.asset(
                                                  'assets/icons/addicon.svg',
                                                  height: 50,
                                                ),
                                                const SizedBox(
                                                  height: 20,
                                                ),
                                                Center(
                                                  child: Text('Add Package',
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: WebStyles.h5(
                                                          color: ColorConsts
                                                              .kHeadingsAndLogosColor)),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }

                                      int i;
                                      if (packagesController.packages.length >=
                                          packagesLimit) {
                                        i = index;
                                      } else {
                                        i = index - 1;
                                      }

                                      return packageCard(
                                        context: context,
                                        isWeb: true,
                                        id: packagesController
                                            .packages[i].bookingItem!.id!,
                                        title:
                                            '${packagesController.packages[i].bookingItem!.name}',
                                        price:
                                            ' ${packagesController.packages[i].bookingItem!.price}',
                                        image:
                                            '${packagesController.packages[i].bookingItem!.coverImage}',
                                        location:
                                            '${packagesController.packages[i].location?.first.address}',
                                        category:
                                            '${packagesController.packages[i].bookingItem!.catagory?.name}',
                                        onPressed: () async {
                                          packagesController
                                                  .selectedPackage.value =
                                              packagesController.packages[i];

                                          final currentPath =
                                              GoRouter.of(context)
                                                  .routerDelegate
                                                  .currentConfiguration
                                                  .fullPath;
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      PackageDetailScreen(
                                                          packageId:
                                                              packagesController
                                                                  .packages[i]
                                                                  .bookingItem!
                                                                  .id!,
                                                          chatId: 0)));
                                          // GoRouter.of(context).go(
                                          //   '$currentPath/${AppRoutes.packagesDetailScreen}/${encodeBookingId(packagesController.packages[i].bookingItem!.id.toString())}',
                                          // );
                                        },
                                      );
                                    },
                                  ),
                          );
                        })
                  ],
                ),
              ),
            )));
  }

  Widget app(context) {
    PackagesController packagesController = Get.find();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(
            top: AlignmentConstants.topPadding,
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
                                  if (packagesController.packages.length >=
                                      packagesLimit) {
                                    return Container();
                                  } else if (packagesController
                                          .packages.length <
                                      packagesLimit) {
                                    return PackagesWidgets()
                                        .createpkgButton(context, () {
                                      PortfolioController portfolioController =
                                          Get.find();
                                      portfolioController.getPortfolioBe();
                                      packagesController.resetControllers();
                                      final currentPath = GoRouter.of(context)
                                          .routerDelegate
                                          .currentConfiguration
                                          .fullPath;
                                      GoRouter.of(context).go(
                                          '$currentPath/${AppRoutes.createPackageScreen}');
                                    });
                                  }
                                }
                                return packageCard(
                                  context: context,
                                  isWeb: false,
                                  id: packagesController
                                      .packages[index - 1].bookingItem!.id!,
                                  title:
                                      '${packagesController.packages[index - 1].bookingItem!.name}',
                                  price:
                                      ' ${packagesController.packages[index - 1].bookingItem!.price}',
                                  image:
                                      '${packagesController.packages[index - 1].bookingItem!.coverImage}',
                                  location: packagesController
                                          .packages[index - 1].location!.isEmpty
                                      ? ""
                                      : '${packagesController.packages[index - 1].location?.first.address}',
                                  category:
                                      '${packagesController.packages[index - 1].bookingItem!.catagory?.name}',
                                  onPressed: () async {
                                    final currentPath = GoRouter.of(context)
                                        .routerDelegate
                                        .currentConfiguration
                                        .fullPath;
                                    packagesController.selectedPackage.value =
                                        packagesController.packages[index - 1];
                                    GoRouter.of(context).go(
                                        '$currentPath/${AppRoutes.packagesDetailScreen}/${encodeBookingId(packagesController.packages[index - 1].bookingItem!.id.toString())}',
                                        extra: packagesController
                                            .packages[index - 1]);
                                  },
                                );
                              },
                            ))),
                )),
            AlignmentConstants().bottomPaddingConst(context)
          ],
        ),
      ),
    );
  }

  Widget shimmerPackageCard(
    BuildContext context,
  ) {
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
      bool? isWeb,
      required String price,
      required String image,
      required String location,
      required Function() onPressed,
      context,
      required int id}) {
    return GestureDetector(
        onTap: onPressed,
        child: Container(
          margin: EdgeInsets.symmetric(
              vertical: isWeb! ? 0 : AlignmentConstants.spaceBetweenCards),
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
                    height: isWeb ? 210 : 200,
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
                      child: SizedBox(
                        height: isWeb ? 210 : 200,
                        child: const Icon(
                          Icons.image,
                          size: 50,
                        ),
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
              ),
              SizedBox(height: isWeb ? 15 : 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.only(left: 10),
                      child: Text(title.capitalize!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              isWeb ? WebStyles.h6Bold() : WebStyles.h7bold()),
                    ),
                  ),
                  const SizedBox(
                    width: 12,
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.only(right: 10),
                      child: Container(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 17,
                              color: ColorConsts.kCancelButtonColor,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: isWeb
                                    ? AppStyles.smallBody(
                                        ColorConsts.kBodyTextColor)
                                    : AppStyles.smallBodySemiBold(
                                        ColorConsts.kBodyTextColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(category.capitalize!,
                          style: isWeb
                              ? WebStyles.h7(color: ColorConsts.kBodyTextColor)
                              : WebStyles.h7Semibold(
                                  color: ColorConsts.kBodyTextColor)),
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
              SizedBox(height: isWeb ? 10 : 20),
            ],
          ),
        ));
  }
}
