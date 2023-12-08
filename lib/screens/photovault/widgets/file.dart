import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/screens/photovault/viewPicture.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

Widget FileShowWidget(
    {String? url, BuildContext? context, bool? isFile, loading}) {
  String filename = url!.split('/').last;

  if (filename.contains('?')) {
    filename = filename.split('?').first;
  }
  String fileType = filename.split('.').last;
  //remove ?raw=1 from the end of filetypes if they exist
  if (fileType.contains('?')) {
    fileType = fileType.split('?').first;
  }
  bool isImage = false;
  if (fileType == 'jpg' ||
      fileType == 'jpeg' ||
      fileType == 'png' ||
      fileType == 'gif') {
    isImage = true;
  }

  if (isFile == true) {
    return Column(
      children: [
        isImage
            ? GestureDetector(
                onTap: (() => PersistentNavBarNavigator.pushNewScreen(context!,
                    withNavBar: false,
                    screen: ViewPictureScreen(
                      url: url,
                      fromFile: true,
                    ))),
                child: Stack(
                  children: [
                    ImageFiltered(
                      imageFilter: loading == true
                          ? ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0)
                          : ImageFilter.blur(sigmaX: 0.0, sigmaY: 0.0),
                      child: Container(
                        decoration:
                            BoxDecoration(color: Colors.white.withOpacity(0.0)),
                        child: Image.file(
                          File(url),
                          height: 100,
                          width: 100,
                        ),
                      ),
                    ),
                    loading == true
                        ? Positioned(
                            left: 9,
                            right: 9,
                            bottom: 10,
                            child: Container(
                              decoration: const BoxDecoration(
                                color: ColorConsts.kBackgroundColor,
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 5,
                              ),
                            ),
                          )
                        : const SizedBox(),
                    loading == true
                        ? Positioned(
                            left: 9,
                            right: 9,
                            bottom: 27,
                            child: Container(
                              child: const Text(
                                '533kb/2mb',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 10,
                                    fontFamily: kFontFamily,
                                    fontWeight: FontWeight.w600,
                                    color: ColorConsts.kBackgroundColor),
                              ),
                            ),
                          )
                        : const SizedBox(),
                    loading == true
                        ? Positioned(
                            left: 9,
                            right: 80,
                            bottom: 10,
                            child: Container(
                              decoration: BoxDecoration(
                                  color: ColorConsts.kBodyTextColor,
                                  borderRadius: BorderRadius.circular(
                                      AlignmentConstants.borderRadius),
                                  border: Border.all(
                                      color: ColorConsts.kBodyTextColor)),
                              padding: const EdgeInsets.symmetric(
                                vertical: 4,
                              ),
                            ))
                        : const SizedBox()
                  ],
                ))
            : GestureDetector(
                onLongPress: () {
                  //show menu options
                },
                onTap: () {
                  //show the popup which says you can't view this file it can be viewed after downloading
                  ScaffoldMessenger.of(context!).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'You can\'t view this file, you can download it and view it later'),
                      duration: Duration(seconds: 3),
                    ),
                  );
                },
                child: Container(
                  height: 100,
                  width: 100,
                  color: Colors.grey,
                  child: Center(
                    child: Text(
                      fileType,
                      style: Theme.of(context!).textTheme.bodyLarge,
                    ),
                  ),
                ),
              ),
        const SizedBox(
          height: 10,
        ),
        Text(
          filename,
          style: Theme.of(context!).textTheme.bodyLarge,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  } else {
    return Container(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          isImage
              ? GestureDetector(
                  onTap: (() =>
                      PersistentNavBarNavigator.pushNewScreen(context!,
                          withNavBar: false,
                          screen: ViewPictureScreen(
                            url: url,
                            fromFile: false,
                          ))),
                  child: Image.network(
                    url,
                    height: 100,
                    width: 100,
                  ),
                )
              : GestureDetector(
                  onLongPress: () {
                    //show menu options
                  },
                  onTap: () {
                    //show the popup which says you can't view this file it can be viewed after downloading
                    ScaffoldMessenger.of(context!).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'You can\'t view this file, you can download it and view it later'),
                        duration: Duration(seconds: 3),
                      ),
                    );
                  },
                  child: Container(
                    height: 100,
                    width: 100,
                    color: Colors.grey,
                    child: Center(
                      child: Text(
                        fileType,
                        style: Theme.of(context!).textTheme.bodyLarge,
                      ),
                    ),
                  ),
                ),
          const SizedBox(
            height: 10,
          ),
          Text(
            filename,
            style: Theme.of(context!).textTheme.bodyLarge,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
