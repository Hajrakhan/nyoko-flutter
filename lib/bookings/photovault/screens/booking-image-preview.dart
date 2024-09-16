import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/bookings/photovault/file-manager-controller.dart';
import 'package:photo_view/photo_view.dart';

bookingImagePreview(context, currentIndex) {
  FileManagerController fileManagerController = Get.find();
  PageController pageController = PageController(initialPage: currentIndex);
  print(fileManagerController.allFiles[currentIndex]["url"].split("/"));

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.only(bottom: 69),
        child: StatefulBuilder(
          builder: (context, setState) {
            return Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  color: Colors.black.withOpacity(0.8),
                  padding: const EdgeInsets.only(
                      bottom: 100, top: 40), // Adjust for preview at the bottom
                  child: PageView.builder(
                    controller: pageController,
                    itemCount: fileManagerController.allFiles.length,
                    onPageChanged: (index) {
                      setState(() {
                        currentIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return fileManagerController.allFiles.value[currentIndex]
                                  ["isFile"] ==
                              true
                          ? PhotoView(
                              imageProvider: FileImage(File(
                                  fileManagerController.allFiles[currentIndex]
                                      ['url'])),
                              minScale: PhotoViewComputedScale.contained * 0.8,
                              maxScale: PhotoViewComputedScale.covered * 2,
                              enableRotation: true,
                            )
                          : PhotoView(
                              imageProvider: imageLoaderProvider(
                                  fileManagerController.allFiles[currentIndex]
                                      ['url']),
                              minScale: PhotoViewComputedScale.contained * 0.8,
                              maxScale: PhotoViewComputedScale.covered * 2,
                              enableRotation: true,
                            );
                    },
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      InkWell(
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
                      SizedBox(
                        width: 50,
                      ),
                    ],
                  ),
                ),
                Positioned(
                    bottom: 80,
                    child: Text(
                      fileManagerController.allFiles[currentIndex]['url']
                          .split('/')
                          .last
                          .split('?')
                          .first,
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: ColorConsts.kHeadingsAndLogosColor),
                    )),
                Positioned(
                  bottom: 0, // Adjust this for preview height
                  left: 10,
                  right: 10,
                  child: SizedBox(
                    height: 70,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: fileManagerController.allFiles.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              currentIndex = index;
                            });
                          },
                          child: Container(
                            width: 70,
                            margin: const EdgeInsets.only(right: 5),
                            height: 70,
                            decoration: BoxDecoration(
                              border: currentIndex == index
                                  ? Border.all(
                                      color: ColorConsts.kBodyTextColor,
                                      width: 1,
                                    )
                                  : null,
                              borderRadius: BorderRadius.circular(
                                  AlignmentConstants.borderRadius),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                  AlignmentConstants.borderRadius),
                              child: fileManagerController.allFiles[index]
                                          ["isFile"] ==
                                      true
                                  ? Image.file(
                                      File(
                                        fileManagerController.allFiles[index]
                                            ['url'],
                                      ),
                                      fit: BoxFit.cover,
                                    )
                                  : imageLoader(
                                      fileManagerController.allFiles[index]
                                          ["url"],
                                      fit: BoxFit.cover,
                                    ),
                            ),
                          ),
                        );
                      },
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
