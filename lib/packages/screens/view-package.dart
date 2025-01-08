import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/env_file.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/screens/edit-package.dart';
import 'package:nyoko/packages/screens/view-web.dart';
import 'package:nyoko/packages/widgets/reused-widgets.dart';
import 'package:path/path.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shimmer/shimmer.dart';

import '../../Utils/consts/color_consts.dart';

class PackageDetailScreen extends StatelessWidget {
  PackageModel? packageModel;
  int packageId;
  PackageDetailScreen({super.key, this.packageModel, required this.packageId});
  PackagesController packagesController = Get.find();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final places = FlutterGooglePlacesSdk(envConsts().GOOGLE_MAP_API_KEY);
  Future<FindAutocompletePredictionsResponse> predictions =
      Future.value(const FindAutocompletePredictionsResponse([]));
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    if (packageModel != null) {
      packagesController.selectedPackage.value = packageModel!;
    } else {
      packagesController.getPackageById(packageId);
    }
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return PackageDetailWeb();
      } else {
        return app(context);
      }
    });
  }

  Widget app(context) {
    return SafeArea(
        child: Scaffold(
            extendBodyBehindAppBar: true,
            key: _scaffoldKey,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
            body: SingleChildScrollView(
              child: Container(
                  child: Obx(
                () => packagesController.isLoading.value == true
                    ? shimmerLoading(context)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PackagesWidgets.coverImage(packagesController
                              .selectedPackage.value.bookingItem!.coverImage!),
                          const SizedBox(
                            height: 30,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                                left: AlignmentConstants.horizontalPadding,
                                right: AlignmentConstants.horizontalPadding),
                            child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                            packagesController.selectedPackage
                                                    .value.bookingItem?.name!
                                                    .toString()
                                                    .capitalize ??
                                                "",
                                            style: AppStyles.headingSemiBold()),
                                      ),
                                      PopupMenuButton<String>(
                                        //theme settings
                                        color: ColorConsts.kCardsColor,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        elevation: 10,

                                        onSelected: (value) {
                                          if (value == 'delete') {
                                            // delete option
                                            showCupertinoDialog(
                                                context: context,
                                                builder:
                                                    (BuildContext context) =>
                                                        CupertinoAlertDialog(
                                                          title: const Padding(
                                                            padding:
                                                                EdgeInsets.only(
                                                                    bottom: 10),
                                                            child: Text(
                                                              'Delete',
                                                              style: TextStyle(
                                                                  fontFamily:
                                                                      kFontFamily,
                                                                  fontSize: 16,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                          ),
                                                          content: const Text(
                                                            'Are you sure you want to delete this package?',
                                                            style: TextStyle(
                                                                fontSize: 14,
                                                                fontFamily:
                                                                    kFontFamily,
                                                                color: ColorConsts
                                                                    .kBodyTextColor,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400),
                                                          ),
                                                          actions: [
                                                            CupertinoDialogAction(
                                                              child: const Text(
                                                                'Cancel',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .white),
                                                              ),
                                                              onPressed: () {
                                                                Navigator.pop(
                                                                    context);
                                                              },
                                                            ),
                                                            CupertinoDialogAction(
                                                                child: const Text(
                                                                    'Delete',
                                                                    style: TextStyle(
                                                                        color: ColorConsts
                                                                            .kCancelButtonColor)),
                                                                onPressed: () => packagesController.deletePackage(
                                                                    packagesController
                                                                        .selectedPackage
                                                                        .value
                                                                        .bookingItem!
                                                                        .id!,
                                                                    context)),
                                                          ],
                                                        )).then((value) => {
                                                  Navigator.pop(context),
                                                });
                                          } else if (value == 'edit') {
                                            packagesController.error.value = "";
                                            packagesController.isError.value =
                                                false;

                                            // packagesController
                                            // .initializeEditPackage(index);

                                            // Navigator.of(context).push(
                                            //     MaterialPageRoute(
                                            //         builder: (context) =>
                                            //             EditPkgApp(index: index)));
                                          }
                                        },
                                        itemBuilder: (BuildContext context) =>
                                            <PopupMenuEntry<String>>[
                                          const PopupMenuItem<String>(
                                            value: 'delete',
                                            child: Text('Delete'),
                                          ),
                                          const PopupMenuItem<String>(
                                            value: 'edit',
                                            child: Text('Edit'),
                                          ),
                                        ],
                                        child: const Icon(
                                          Icons.more_vert,
                                          color: ColorConsts
                                              .kHeadingsAndLogosColor,
                                        ),
                                      ),
                                    ],
                                  ),

                                  //heading for package details
                                  if (packagesController.selectedPackage.value!
                                              .bookingItem?.portfolioImages !=
                                          null &&
                                      packagesController
                                          .selectedPackage
                                          .value!
                                          .bookingItem!
                                          .portfolioImages!
                                          .isNotEmpty)
                                    Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(
                                            height: 30,
                                          ),
                                          Text('Portfolio Images',
                                              style: AppStyles
                                                  .mediumSemiBoldBody()),
                                          const SizedBox(
                                              height: AlignmentConstants
                                                      .spaceBetweenCards +
                                                  10),
                                          Obx(() {
                                            // Prepare the portfolio images list
                                            final portfolioImages =
                                                packagesController.packages
                                                            .isNotEmpty &&
                                                        packagesController
                                                                .selectedPackage
                                                                .value!
                                                                .bookingItem !=
                                                            null &&
                                                        packagesController
                                                                .selectedPackage
                                                                .value!
                                                                .bookingItem!
                                                                .portfolioImages !=
                                                            null
                                                    ? packagesController
                                                        .selectedPackage
                                                        .value!
                                                        .bookingItem!
                                                        .portfolioImages!
                                                    : [];

                                            return SizedBox(
                                              height: 110,
                                              child: ListView.builder(
                                                scrollDirection:
                                                    Axis.horizontal,
                                                itemCount: portfolioImages
                                                    .length, // Use the prepared list
                                                itemBuilder: (context, index1) {
                                                  return GestureDetector(
                                                    onTap: () {
                                                      currentIndex = index1;
                                                      _showImagePreview(
                                                          context);
                                                    },
                                                    child: Container(
                                                      width: 120,
                                                      margin:
                                                          const EdgeInsets.only(
                                                              right: 10),
                                                      height: 115,
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                                AlignmentConstants
                                                                    .borderRadius),
                                                      ),
                                                      child: ClipRRect(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                                AlignmentConstants
                                                                    .borderRadius),
                                                        child: imageLoader(
                                                            portfolioImages[
                                                                    index1]
                                                                .file), // Use the prepared list
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            );
                                          }),
                                        ]),

                                  const SizedBox(
                                    height: 30,
                                  ),
                                  //heading for package details
                                  Text('Package Details',
                                      style: AppStyles.mediumSemiBoldBody()),

                                  const SizedBox(
                                    height:
                                        AlignmentConstants.spaceBetweenCards,
                                  ),
                                  Text(
                                      packagesController.selectedPackage.value!
                                              .bookingItem?.description ??
                                          "",
                                      style: AppStyles.mediumBody()),
                                  const SizedBox(
                                    height:
                                        AlignmentConstants.spaceBetweenCards,
                                  ),
                                  Text('Price',
                                      style: AppStyles.mediumSemiBoldBody()),
                                  const SizedBox(
                                    height:
                                        AlignmentConstants.spaceBetweenCards,
                                  ),
                                  Text(
                                      packagesController.selectedPackage.value!
                                              .bookingItem?.price ??
                                          "",
                                      style: AppStyles.mediumBody()),
                                  const SizedBox(
                                    height:
                                        AlignmentConstants.spaceBetweenCards,
                                  ),
                                  Obx(() => Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          //heading of locations
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text('Location',
                                                  style: AppStyles
                                                      .mediumSemiBoldBody()),
                                            ],
                                          ),

                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: AlignmentConstants
                                                  .spaceBetweenCards,
                                            ),
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        AlignmentConstants
                                                            .borderRadius)),
                                            child: Wrap(
                                              clipBehavior: Clip.antiAlias,
                                              spacing: 10,
                                              children: [
                                                if (packagesController
                                                    .packages.isNotEmpty)
                                                  if (packagesController
                                                      .selectedPackage
                                                      .value!
                                                      .location!
                                                      .isNotEmpty)
                                                    Chip(
                                                      padding: EdgeInsets.zero,
                                                      shape: const RoundedRectangleBorder(
                                                          borderRadius: BorderRadius
                                                              .all(Radius.circular(
                                                                  AlignmentConstants
                                                                      .borderRadius))),
                                                      backgroundColor:
                                                          ColorConsts.other,
                                                      label: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Flexible(
                                                            child: Text(
                                                              packagesController
                                                                      .selectedPackage
                                                                      .value!
                                                                      .location![
                                                                          0]
                                                                      .address ??
                                                                  "",
                                                              style: const TextStyle(
                                                                  fontSize: 15,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400,
                                                                  color: ColorConsts
                                                                      .kHeadingsAndLogosColor),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ))
                                ]),
                          )
                        ],
                      ),
              )),
            )));
  }

  shimmerLoading(context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: Shimmer.fromColors(
              baseColor: ColorConsts.kCardsColor,
              highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
              child: Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.55,
                color: ColorConsts.kCardsColor,
              )),
        ),
        Shimmer.fromColors(
            baseColor: ColorConsts.kCardsColor,
            highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
            child: Container(
                margin: EdgeInsets.only(bottom: 10),
                color: ColorConsts.kCardsColor,
                height: 20,
                width: 170)),
        Shimmer.fromColors(
            baseColor: ColorConsts.kCardsColor,
            highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
            child: Container(
                margin: EdgeInsets.only(bottom: 10),
                color: ColorConsts.kCardsColor,
                height: 20,
                width: 130)),
      ],
    );
  }

  static Widget packageHeading(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(title.toUpperCase(),
          style: AppStyles.bodyBold(
            color: ColorConsts.kBodyTextColor,
          )),
    );
  }

  void _showImagePreview(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.only(bottom: 69),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Stack(
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    color: ColorConsts.kBackgroundColor,
                    padding: const EdgeInsets.only(bottom: 60),
                    height: MediaQuery.of(context).size.height * 0.9,
                    child: PageView.builder(
                      itemCount: packagesController.selectedPackage.value!
                          .bookingItem!.portfolioImages!.length,
                      onPageChanged: (index) {
                        setState(() {
                          currentIndex = index;
                        });
                      },
                      itemBuilder: (context, index1) {
                        return PhotoView(
                          imageProvider: imageLoaderProvider(packagesController
                              .selectedPackage
                              .value!
                              .bookingItem!
                              .portfolioImages![currentIndex]
                              .file),
                          minScale: PhotoViewComputedScale.contained * 0.9,
                          maxScale: PhotoViewComputedScale.covered * 2,
                          enableRotation: true,
                        );
                      },
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.1,
                        child: const CircleAvatar(
                          backgroundColor: Color(0xff3A3B3B),
                          child: ClipOval(
                            child: Icon(Icons.close,
                                color: ColorConsts.kHeadingsAndLogosColor),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
