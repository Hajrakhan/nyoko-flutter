import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/screens/edit-package.dart';
import 'package:nyoko/packages/screens/edit-web.dart';
import 'package:nyoko/packages/widgets/reused-widgets.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

ViewPackageWeb(context, index) {
  PackagesController packagesController = Get.find();
  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);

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
                      child: Scrollbar(
                        child: ListView.builder(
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
                                                                                          })
                                                                                    ],
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            );
                                                                          }));
                                                            })));
                                              } else if (value == 'edit') {
                                                packagesController.error.value =
                                                    "";
                                                packagesController
                                                    .isError.value = false;

                                                packagesController
                                                    .initializeEditPackage(
                                                        index);
                                                Navigator.of(context).pop();

                                                return editPackageWeb(
                                                    context, index);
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
                                            "",
                                        style: WebStyles.h6(
                                            color: ColorConsts.kBodyTextColor)),
                                    const SizedBox(height: 30),
                                    showRow(
                                        "Category",
                                        packagesController
                                            .packages[index].catagory!.name),
                                    showRow(
                                      'Price',
                                      packagesController.packages[index]
                                              .bookingItem?.price ??
                                          "",
                                    ),
                                    showRow(
                                      'Location',
                                      packagesController.packages[index]
                                              .location![0].address ??
                                          "",
                                    ),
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

Widget showRow(title, value) {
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
        Text(value ?? "",
            style: WebStyles.h5Bold(color: ColorConsts.kBodyTextColor)),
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
