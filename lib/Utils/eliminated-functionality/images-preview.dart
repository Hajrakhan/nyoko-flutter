// import 'dart:io';

// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:nyoko/Utils/consts/alignment_consts.dart';
// import 'package:nyoko/Utils/consts/color_consts.dart';
// import 'package:nyoko/Utils/functions/image_loader.dart';
// import 'package:nyoko/Utils/eliminated-functionality/file-manager-controller.dart';
// import 'package:photo_view/photo_view.dart';

// class BookingImagePreviews {
//   view(
//       {context,
//       int? currentIndex,
//       required bool isUser,
//       List<String>? imageUrls,
//       bool? isWeb,
//       int? initialIndex}) {
//     if (isWeb!) {
//       return showDialog(
//           context: context,
//           builder: (BuildContext context) {
//             return Dialog(
//                 backgroundColor: Colors.transparent,
//                 insetPadding: EdgeInsets.zero,
//                 child: Container(
//                     height: MediaQuery.of(context).size.height * 0.9,
//                     width: MediaQuery.of(context).size.width * 0.9,
//                     child: isUser
//                         ? userBookingImagesPreview(
//                             context, initialIndex!, imageUrls!, true)
//                         : photographerbookingImagePreview(
//                             context, currentIndex, true)));
//           });
//     } else {
//       showDialog(
//           context: context,
//           builder: (BuildContext context) {
//             return Dialog(
//                 backgroundColor: Colors.transparent,
//                 insetPadding: const EdgeInsets.only(bottom: 69),
//                 child: isUser
//                     ? userBookingImagesPreview(
//                         context, initialIndex!, imageUrls!, true)
//                     : photographerbookingImagePreview(
//                         context, currentIndex, false));
//           });
//     }
//   }

//   userBookingImagesPreview(
//       BuildContext context, int initialIndex, List<String> imageUrls, isWeb) {
//     PageController pageController = PageController(initialPage: initialIndex);

//     return StatefulBuilder(builder: (context, setState) {
//       return Stack(
//         alignment: Alignment.bottomCenter,
//         children: [
//           Container(
//             color: Colors.black.withOpacity(0.8),
//             padding: const EdgeInsets.only(bottom: 100, top: 40),
//             child: PageView.builder(
//               controller: pageController,
//               itemCount: imageUrls.length,
//               onPageChanged: (index) {
//                 setState(() {
//                   initialIndex = index;
//                 });
//               },
//               itemBuilder: (context, index) {
//                 return PhotoView(
//                   imageProvider: NetworkImage(imageUrls[initialIndex]),
//                   minScale: PhotoViewComputedScale.contained * 0.8,
//                   maxScale: PhotoViewComputedScale.covered * 2,
//                   enableRotation: true,
//                 );
//               },
//             ),
//           ),
//           isWeb
//               ? Positioned(top: 10, right: 10, child: backButton1(context))
//               : Positioned(top: 10, left: 10, child: backButton1(context)),
//           Positioned(
//             bottom: 80,
//             child: Text(
//               imageUrls[initialIndex].split('/').last.split('?').first,
//               style: const TextStyle(
//                 fontSize: 11,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//           Positioned(
//             bottom: 0,
//             left: 10,
//             right: 10,
//             child: Container(
//               alignment: isWeb ? Alignment.center : Alignment.centerLeft,
//               height: 70,
//               child: ListView.builder(
//                 scrollDirection: Axis.horizontal,
//                 itemCount: imageUrls.length,
//                 itemBuilder: (context, index) {
//                   return GestureDetector(
//                     onTap: () {
//                       setState(() {
//                         initialIndex = index;
//                       });
//                     },
//                     child: Container(
//                       width: 70,
//                       margin: const EdgeInsets.only(right: 5),
//                       height: 70,
//                       decoration: BoxDecoration(
//                         border: initialIndex == index
//                             ? Border.all(color: Colors.white, width: 1)
//                             : null,
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: ClipRRect(
//                         borderRadius: BorderRadius.circular(8),
//                         child: Image.network(
//                           imageUrls[index],
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),
//         ],
//       );
//     });
//   }

//   photographerbookingImagePreview(context, currentIndex, isWeb) {
//     FileManagerController fileManagerController = Get.find();
//     PageController pageController = PageController(initialPage: currentIndex);

//     return StatefulBuilder(builder: (context, setState) {
//       return Stack(
//         alignment: Alignment.bottomCenter,
//         children: [
//           Container(
//             color: Colors.black.withOpacity(0.8),
//             padding: const EdgeInsets.only(
//                 bottom: 100, top: 40), // Adjust for preview at the bottom
//             child: PageView.builder(
//               controller: pageController,
//               itemCount: fileManagerController.allFiles.length,
//               onPageChanged: (index) {
//                 setState(() {
//                   currentIndex = index;
//                 });
//               },
//               itemBuilder: (context, index) {
//                 return fileManagerController.allFiles.value[currentIndex]
//                             ["isFile"] ==
//                         true
//                     ? kIsWeb
//                         ? PhotoView(
//                             imageProvider: NetworkImage(
//                               fileManagerController.allFiles[currentIndex]
//                                   ['url'],
//                             ),
//                             minScale: PhotoViewComputedScale.contained * 0.8,
//                             maxScale: PhotoViewComputedScale.covered * 2,
//                             enableRotation: true,
//                           )
//                         : PhotoView(
//                             imageProvider: FileImage(File(fileManagerController
//                                 .allFiles[currentIndex]['url'])),
//                             minScale: PhotoViewComputedScale.contained * 0.8,
//                             maxScale: PhotoViewComputedScale.covered * 2,
//                             enableRotation: true,
//                           )
//                     : PhotoView(
//                         imageProvider: imageLoaderProvider(fileManagerController
//                             .allFiles[currentIndex]['url']),
//                         minScale: PhotoViewComputedScale.contained * 0.8,
//                         maxScale: PhotoViewComputedScale.covered * 2,
//                         enableRotation: true,
//                       );
//               },
//             ),
//           ),
//           isWeb
//               ? Positioned(top: 10, right: 10, child: backButton1(context))
//               : Positioned(top: 10, left: 10, child: backButton1(context)),
//           Positioned(
//               bottom: 80,
//               child: Text(
//                 fileManagerController.allFiles[currentIndex]['url']
//                     .split('/')
//                     .last
//                     .split('?')
//                     .first,
//                 style: const TextStyle(
//                     fontSize: 11,
//                     fontWeight: FontWeight.w600,
//                     color: ColorConsts.kHeadingsAndLogosColor),
//               )),
//           Positioned(
//             bottom: 0, // Adjust this for preview height
//             left: 10,
//             right: 10,
//             child: SizedBox(
//               height: 70,
//               child: ListView.builder(
//                 scrollDirection: Axis.horizontal,
//                 itemCount: fileManagerController.allFiles.length,
//                 itemBuilder: (context, index) {
//                   return GestureDetector(
//                     onTap: () {
//                       setState(() {
//                         currentIndex = index;
//                       });
//                     },
//                     child: Container(
//                       width: 70,
//                       margin: const EdgeInsets.only(right: 5),
//                       height: 70,
//                       decoration: BoxDecoration(
//                         border: currentIndex == index
//                             ? Border.all(
//                                 color: ColorConsts.kBodyTextColor,
//                                 width: 1,
//                               )
//                             : null,
//                         borderRadius: BorderRadius.circular(
//                             AlignmentConstants.borderRadius),
//                       ),
//                       child: ClipRRect(
//                         borderRadius: BorderRadius.circular(
//                             AlignmentConstants.borderRadius),
//                         child: fileManagerController.allFiles[index]
//                                     ["isFile"] ==
//                                 true
//                             ? kIsWeb
//                                 ? Image.network(
//                                     fileManagerController.allFiles[index]
//                                         ['url'],
//                                     fit: BoxFit.cover,
//                                   )
//                                 : Image.file(
//                                     File(
//                                       fileManagerController.allFiles[index]
//                                           ['url'],
//                                     ),
//                                     fit: BoxFit.cover,
//                                   )
//                             : imageLoader(
//                                 fileManagerController.allFiles[index]["url"],
//                                 fit: BoxFit.cover,
//                               ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),
//         ],
//       );
//     });
//   }

//   Widget backButton1(context) {
//     return Row(
//       children: [
//         InkWell(
//           onTap: () {
//             Navigator.of(context).pop();
//           },
//           child: const CircleAvatar(
//             backgroundColor: Color(0xff3A3B3B),
//             child: Icon(Icons.close, color: Colors.white),
//           ),
//         ),
//       ],
//     );
//   }
// }
