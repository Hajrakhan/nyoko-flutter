import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/screens/edit-package.dart';
import 'package:nyoko/packages/widgets/reused-widgets.dart';

ViewPackageWeb(context, index) {
  PackagesController packagesController = Get.find();
  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);
  final yourScrollController = ScrollController();
  return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
          backgroundColor: ColorConsts.popupColor,
          content: StatefulBuilder(builder: (context, setState) {
            return SizedBox(
              width: MediaQuery.of(context).size.width * 0.5,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      WebReusedWidgets().backButton(context),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: ScrollbarTheme(
                      data: ScrollbarThemeData(
                        thumbColor: WidgetStateProperty.all(
                            ColorConsts.kBackgroundColor),
                        radius: const Radius.circular(20),
                      ),
                      child: RawScrollbar(
                        thumbColor: ColorConsts.kCardsColor,
                        radius: const Radius.circular(20),
                        thumbVisibility: true,
                        controller: yourScrollController,
                        thickness: 10,
                        trackVisibility: true,
                        child: ListView.builder(
                          controller: yourScrollController,
                          shrinkWrap: true,
                          itemCount: 1,
                          itemBuilder: (context, _) {
                            return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    PackagesWidgets.coverImage(index),
                                    Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                top: 30, bottom: 30),
                                            child: Text(
                                                packagesController
                                                        .packages[index]
                                                        .bookingItem
                                                        ?.name!
                                                        .toString()
                                                        .capitalize ??
                                                    "",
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
                                                    builder: (context) =>
                                                        AlertDialog(
                                                            backgroundColor:
                                                                ColorConsts
                                                                    .popupColor,
                                                            content: StatefulBuilder(
                                                                builder: (context,
                                                                    setState) {
                                                              return SizedBox(
                                                                  width: MediaQuery.of(
                                                                              context)
                                                                          .size
                                                                          .width *
                                                                      0.34,
                                                                  child: ListView
                                                                      .builder(
                                                                          shrinkWrap:
                                                                              true,
                                                                          itemCount:
                                                                              1,
                                                                          itemBuilder:
                                                                              (context, _) {
                                                                            return Column(
                                                                              children: [
                                                                                Row(
                                                                                  mainAxisAlignment: MainAxisAlignment.end,
                                                                                  children: [
                                                                                    WebReusedWidgets().backButton(context),
                                                                                  ],
                                                                                ),
                                                                                Padding(
                                                                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                                                                  child: Text('Delete', style: WebStyles.h20Bold()),
                                                                                ),
                                                                                Text('Are you sure you want to delete this package?', style: WebStyles.h6(color: ColorConsts.kBodyTextColor)),
                                                                                Padding(
                                                                                  padding: const EdgeInsets.only(top: 30, bottom: 20),
                                                                                  child: Row(
                                                                                    mainAxisAlignment: MainAxisAlignment.center,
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
                                                                                          color: ColorConsts.kCancelButtonColor,
                                                                                          fill: true,
                                                                                          onPressed: () async {
                                                                                            await packagesController.deletePackage(index, context);
                                                                                            Navigator.pop(context);
                                                                                            Navigator.pop(context);
                                                                                          })
                                                                                    ],
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            );
                                                                          }));
                                                            })));
                                              } else if (value == 'edit') {
                                                packagesController
                                                    .initializeEditPackage(
                                                        index);
                                                editPkgWeb(context, index);

                                                // packagesController.error.value =
                                                //     "";
                                                // packagesController
                                                //     .isError.value = false;

                                                // Navigator.of(context).pop();
                                                // editPkgWeb(context, index);
                                              }
                                            },
                                            itemBuilder:
                                                (BuildContext context) =>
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
                                    if (packagesController.packages[index]
                                                .bookingItem?.portfolioImages !=
                                            null &&
                                        packagesController
                                            .packages[index]
                                            .bookingItem!
                                            .portfolioImages!
                                            .isNotEmpty)
                                      Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text('Portfolio Images',
                                                style: WebStyles.h5Bold(
                                                    color: ColorConsts
                                                        .kTextColor)),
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
                                                                  .packages[
                                                                      index]
                                                                  .bookingItem !=
                                                              null &&
                                                          packagesController
                                                                  .packages[
                                                                      index]
                                                                  .bookingItem!
                                                                  .portfolioImages !=
                                                              null
                                                      ? packagesController
                                                          .packages[index]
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
                                                  itemBuilder:
                                                      (context, index1) {
                                                    return GestureDetector(
                                                      onTap: () {
                                                        // currentIndex = index1;
                                                        // _showImagePreview(context);
                                                      },
                                                      child: Container(
                                                        width: 120,
                                                        margin: const EdgeInsets
                                                            .only(
                                                            right: 10,
                                                            bottom: 20),
                                                        height: 115,
                                                        decoration:
                                                            BoxDecoration(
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

                                    Text('Package Details',
                                        style: WebStyles.h5Bold(
                                            color: ColorConsts.kTextColor)),
                                    const SizedBox(
                                      height:
                                          AlignmentConstants.spaceBetweenCards,
                                    ),
                                    Text(
                                        packagesController.packages[index]
                                                .bookingItem?.description ??
                                            "s",
                                        style: WebStyles.h6(
                                            color: ColorConsts.kBodyTextColor)),
                                    const SizedBox(height: 30),
                                    showRow(
                                        "Category",
                                        packagesController
                                            .packages[index].catagory!.name,
                                        context),
                                    showRow(
                                        'Price',
                                        packagesController.packages[index]
                                                .bookingItem?.price ??
                                            "",
                                        context),
                                    showRow(
                                        'Location',
                                        packagesController.packages[index]
                                                .location![0].address ??
                                            "",
                                        context),
                                    SizedBox(
                                      height: 30,
                                    )
                                  ],
                                ));
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          })));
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
