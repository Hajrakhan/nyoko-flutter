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

    double itemHeight = size.height * 0.7;
    double itemHeight1 = size.height * 0.6;

    final double width1 = size.width * 0.45;
    final double width2 = size.width * 0.35;
    final double imageWidth = size.width * 0.2;
    final double imageHeight = size.height * 0.1;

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
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    AlignmentConstants.borderRadius),
                                child: CachedNetworkImage(
                                  fit: BoxFit.cover,
                                  imageUrl: packagesController
                                      .packages[index].bookingItem!.coverImage!,
                                  height: itemHeight,
                                  width: width1,
                                  placeholder: (context, url) => Center(
                                    child: Shimmer.fromColors(
                                      baseColor: Colors.black,
                                      highlightColor: Colors.grey,
                                      child: SizedBox(
                                        height: itemHeight,
                                        child: const Icon(
                                          Icons.image,
                                          size: 50,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const Padding(padding: EdgeInsets.only(left: 40)),
                              Container(
                                width: width2,
                                height: itemHeight,
                                child: GridView.builder(
                                  padding: EdgeInsets.zero,
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 25,
                                    mainAxisSpacing: 25,
                                    childAspectRatio: 1.1,
                                  ),
                                  itemCount: packagesController
                                              .getPortfolioImages(index)
                                              .length >
                                          4
                                      ? 4
                                      : packagesController
                                          .getPortfolioImages(index)
                                          .length,
                                  itemBuilder: (context, index1) {
                                    return Container(
                                      height: imageHeight,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                            AlignmentConstants.borderRadius),
                                        child: CachedNetworkImage(
                                          fit: BoxFit.cover,
                                          imageUrl: packagesController
                                              .getPortfolioImages(index)[index1]
                                              .file,
                                          height: imageHeight,
                                          width: imageWidth,
                                          placeholder: (context, url) => Center(
                                            child: Shimmer.fromColors(
                                              baseColor: Colors.black,
                                              highlightColor: Colors.grey,
                                              child: SizedBox(
                                                height: itemHeight * 0.5,
                                                child: const Icon(
                                                  Icons.image,
                                                  size: 50,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              )
                            ],
                          ),

                          SizedBox(
                            height: 40,
                          ),
                          // profileWidget()
                        ])))));
  }

//   Widget profileWidget({int? totalReviews, String? rating, context}) {
//     return Container(
//       padding: EdgeInsets.only(top: 20),
//       width: MediaQuery.of(context).size.width * 0.38,
//       child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               margin: const EdgeInsets.only(right: 25),
//               height: 150,
//               width: 150,
//               child: profileController.profile.value.profileImage == ""
//                   ? defaultUserIcon(size: 100, square: true)
//                   : ClipRRect(
//                       borderRadius: BorderRadius.circular(
//                           AlignmentConstants.borderRadius),
//                       child: CachedNetworkImage(
//                         imageUrl: profileController.profile.value.profileImage!,
//                         fit: BoxFit.cover,
//                         height: 150,
//                         width: 150,
//                       ),
//                     ),
//             ),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.start,
//               children: [
//                 Container(
//                   width: MediaQuery.of(context).size.width * 0.2,
//                   padding: const EdgeInsets.only(top: 10),
//                   child: Text(
//                       '${profileController.profile.value.firstName} ${profileController.profile.value.lastName}',
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                       style: WebStyles.h3Bold()),
//                 ),
//                 if (profileController.photographerProfile.value.homeLocation !=
//                     null)
//                   Container(
//                     width: MediaQuery.of(context).size.width * 0.2,
//                     padding: const EdgeInsets.only(top: 10, bottom: 10),
//                     child: Text(profileController.profile.value.homeLocation!,
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                         style: WebStyles.h4()),
//                   ),
//                 RatingWidgets.web(rating: rating)
//               ],
//             )
//           ],
//         ),
//         if (profileController.photographerProfile.value.about != null)
//           ProfileHeading.web("About"),
//         if (profileController.photographerProfile.value.about != null)
//           Padding(
//             padding: const EdgeInsets.only(
//               bottom: 20,
//             ),
//             child: Text(
//               profileController.photographerProfile.value.about ?? "",
//               style: WebStyles.h7(),
//             ),
//           ),
//       ]),
//     );
//   }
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
