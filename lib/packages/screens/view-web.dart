import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/screens/edit-package.dart';
import 'package:nyoko/packages/widgets/reused-widgets.dart';
import 'package:shimmer/shimmer.dart';

class PackageDetailWeb extends StatelessWidget {
  PackageDetailWeb({super.key, required this.index});
  final int index;
  PackagesController packagesController = Get.find();

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    final yourScrollController = ScrollController();

    double itemHeight = 400;
    final double itemWidth = (size.width * 0.64) / 2;
    final screenWidth = MediaQuery.of(context).size.width;

    // Calculate number of columns dynamically based on screen width
    final crossAxisCount = (screenWidth / 150).floor();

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
                          Text(
                              packagesController
                                  .packages[index].bookingItem!.name!,
                              style: WebStyles.h2SemiBold(
                                color: ColorConsts.kHeadingsAndLogosColor,
                              )),
                          SizedBox(
                            height: 20,
                          ),
                          Row(
                            children: [
                              coverImage(),
                              Container(
                                color: Colors.yellow,
                                height: size.height * 0.7,
                                width: size.width * 0.4,
                                child: GridView.builder(
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                    childAspectRatio: 1.0,
                                  ),
                                  padding: const EdgeInsets.all(10),
                                  itemCount: packagesController
                                      .getPortfolioImages(index)
                                      .length,
                                  itemBuilder: (context, index) {
                                    return Container(
                                      height: 500,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        image: DecorationImage(
                                          image: NetworkImage(packagesController
                                              .packages[index]
                                              .bookingItem!
                                              .portfolioImages![index]
                                              .file),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              )
                            ],
                          )
                        ])))));
  }

  Widget coverImage() {
    return CachedNetworkImage(
      imageUrl: packagesController.packages[index].bookingItem!.coverImage!,
      placeholder: (context, url) => Center(
        child: Shimmer.fromColors(
          baseColor: Colors.black,
          highlightColor: Colors.grey,
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.4,
            child: const Icon(
              Icons.image,
              size: 50,
            ),
          ),
        ),
      ),
    );
  }
}

ViewPackageWeb(context, index) {
  PackagesController packagesController = Get.find();
  final places =
      FlutterGooglePlacesSdk("AIzaSyBPeksKlYPwV5r7Xp84EifVReCnqvG6VAE");
  return showDialog(
      context: context,
      builder: (BuildContext context) => CustomDialog(
          showCrossButton: true,
          width: MediaQuery.of(context).size.width * 0.45,
          widget: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PackagesWidgets.coverImage(index),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Container(
                  width: MediaQuery.of(context).size.width * 0.3,
                  padding: const EdgeInsets.only(top: 30, bottom: 30),
                  child: Text(
                      packagesController.packages[index].bookingItem?.name!
                              .toString()
                              .capitalize ??
                          "",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: WebStyles.h4BoldLato()),
                ),
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  color: ColorConsts.kCardsColor,
                  elevation: 10,
                  onSelected: (value) {
                    if (value == 'delete') {
                      showDialog<void>(
                          context: context,
                          builder: (context) => CustomDialog(
                                widget: Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                      child: Text('Delete',
                                          style: WebStyles.h20Bold()),
                                    ),
                                    Text(
                                        'Are you sure you want to delete this package?',
                                        style: WebStyles.h6(
                                            color: ColorConsts.kBodyTextColor)),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          top: 30, bottom: 20),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          button(
                                              title: "Cancel",
                                              disabled: true,
                                              color: ColorConsts.popupColor,
                                              fill: false,
                                              onPressed: () {
                                                Navigator.pop(context);
                                              }),
                                          const SizedBox(
                                            width: 20,
                                          ),
                                          button(
                                              title: "Delete",
                                              disabled: false,
                                              color: ColorConsts
                                                  .kCancelButtonColor,
                                              fill: true,
                                              onPressed: () async {
                                                await packagesController
                                                    .deletePackage(
                                                        index, context);
                                                Navigator.pop(context);
                                                Navigator.pop(context);
                                              })
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                width: MediaQuery.of(context).size.width * 0.3,
                                showCrossButton: true,
                              ));
                    } else if (value == 'edit') {
                      packagesController.initializeEditPackage(index);
                      editPkgWeb(context, index);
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
                    size: 35,
                    color: ColorConsts.kBodyTextColor,
                  ),
                ),
              ]),
              //heading for package details
              if (packagesController
                          .packages[index].bookingItem?.portfolioImages !=
                      null &&
                  packagesController
                      .packages[index].bookingItem!.portfolioImages!.isNotEmpty)
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Portfolio Images',
                      style: WebStyles.h5Bold(color: ColorConsts.kTextColor)),
                  const SizedBox(
                      height: AlignmentConstants.spaceBetweenCards + 10),
                  Obx(() {
                    // Prepare the portfolio images list
                    final portfolioImages =
                        packagesController.packages.isNotEmpty &&
                                packagesController
                                        .packages[index].bookingItem !=
                                    null &&
                                packagesController.packages[index].bookingItem!
                                        .portfolioImages !=
                                    null
                            ? packagesController
                                .packages[index].bookingItem!.portfolioImages!
                            : [];

                    return SizedBox(
                      height: 110,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount:
                            portfolioImages.length, // Use the prepared list
                        itemBuilder: (context, index1) {
                          return GestureDetector(
                            onTap: () {
                              // currentIndex = index1;
                              // _showImagePreview(context);
                            },
                            child: Container(
                              width: 120,
                              margin:
                                  const EdgeInsets.only(right: 10, bottom: 20),
                              height: 115,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                    AlignmentConstants.borderRadius),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    AlignmentConstants.borderRadius),
                                child: imageLoader(portfolioImages[index1]
                                    .file), // Use the prepared list
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }),
                ]),

              Text('Package Details',
                  style: WebStyles.h5Bold(color: ColorConsts.kTextColor)),
              const SizedBox(
                height: AlignmentConstants.spaceBetweenCards,
              ),
              Text(
                  packagesController.packages[index].bookingItem?.description ??
                      "s",
                  style: WebStyles.h6(color: ColorConsts.kBodyTextColor)),
              const SizedBox(height: 30),
              showRow(
                  "Category",
                  packagesController
                      .packages[index].bookingItem!.catagory!.name,
                  context),
              showRow(
                  'Price',
                  packagesController.packages[index].bookingItem?.price ?? "",
                  context),
              showRow(
                  'Location',
                  packagesController.packages[index].location![0].address ?? "",
                  context),
              SizedBox(
                height: 30,
              )
            ],
          )));
}

Widget showRow(title, value, context) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
    decoration: BoxDecoration(
      border: Border.all(width: 0.1, color: ColorConsts.kBodyTextColor),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: WebStyles.h5Bold(color: ColorConsts.kHeadingsAndLogosColor)),
        Container(
          width: MediaQuery.of(context).size.width * 0.2,
          child: Text(value ?? "",
              overflow: TextOverflow.ellipsis,
              style: WebStyles.h5Bold(color: ColorConsts.kBodyTextColor)),
        )
      ],
    ),
  );
}

Widget button(
        {String? title, Color? color, onPressed, bool? fill, bool? disabled}) =>
    ElevatedButton.icon(
      onPressed: () async => onPressed(),
      label: Text(title!, style: AppStyles.bodySemiBold()),
      style: ElevatedButton.styleFrom(
        backgroundColor: fill == false ? color : color!.withOpacity(0.22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(7),
          side: BorderSide(
            color: disabled == true ? Colors.grey : color!,
          ),
        ),
        padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
      ),
    );
