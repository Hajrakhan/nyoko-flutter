// import 'dart:io';
// import 'dart:ui';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:dotted_border/dotted_border.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_easyloading/flutter_easyloading.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:get/get.dart';
// import 'package:nyoko/Utils/consts/alignment_consts.dart';
// import 'package:nyoko/Utils/consts/app_styles.dart';
// import 'package:nyoko/Utils/consts/web-styles.dart';
// import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
// import 'package:nyoko/Utils/text_consts/app_strings.dart';
// import 'package:nyoko/Utils/consts/color_consts.dart';
// import 'package:nyoko/auth/widgets/web-resued-widget.dart';
// import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
// import 'package:nyoko/Utils/eliminated-functionality/photovault-controller.dart';
// import 'package:nyoko/Utils/eliminated-functionality/file-manager-controller.dart';
// import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
// import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
// import 'package:nyoko/bookings/photovault/screens/images-preview.dart';
// import 'package:nyoko/Utils/eliminated-functionality/viewPhotos.dart';
// import 'package:shimmer/shimmer.dart';

// class UploadManagerScreen extends StatelessWidget {
//   final int bookingId;
//   final String bookingStatus;
//   UploadManagerScreen(
//       {super.key, required this.bookingId, required this.bookingStatus});

//   bool? blur = false;
//   PhotovaultController photovaultController = Get.find();
//   BookingDetailController bookingDetailController = Get.find();

//   FileManagerController filerManagerController =
//       Get.put(FileManagerController());

//   @override
//   Widget build(BuildContext context) {
//     filerManagerController.reset();
//     photovaultController.setVariables(bookingDetailController.bookingId);

//     return LayoutBuilder(builder: (context, constraints) {
//       if (constraints.maxWidth > 600) {
//         return web(context);
//       } else {
//         return app(context);
//       }
//     });
//   }

//   Widget web(context) {
//     final yourScrollController = ScrollController();

//     return FlutterEasyLoading(
//         child: Scaffold(
//             appBar: MyAppBar(),
//             body: RawScrollbar(
//               thumbColor: ColorConsts.kCardsColor,
//               radius: const Radius.circular(20),
//               thumbVisibility: true,
//               controller: yourScrollController,
//               thickness: 10,
//               trackVisibility: true,
//               child: SingleChildScrollView(
//                 controller: yourScrollController,
//                 child: Container(
//                   padding: EdgeInsets.only(
//                     top: 30,
//                     left: AlignmentConstants.getHorizontalPaddingWeb(context),
//                     right: AlignmentConstants.getHorizontalPaddingWeb(context),
//                   ),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.start,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       WebReusedWidgets.headingWidget("Upload Photos"),
//                       if (photovaultController.files.isEmpty)
//                         FutureBuilder(
//                             future:
//                                 photovaultController.getDeliverables(bookingId),
//                             builder: (context, snapshot) {
//                               if (snapshot.connectionState ==
//                                   ConnectionState.waiting) {
//                                 return loading();
//                               } else {
//                                 return webWidget();
//                               }
//                             }),
//                       if (photovaultController.files.isNotEmpty) webWidget()
//                     ],
//                   ),
//                 ),
//               ),
//             )));
//   }

//   Widget webWidget() {
//     return Column(
//       children: [
//         Padding(
//           padding: const EdgeInsets.symmetric(vertical: 30),
//           child: totalImages(),
//         ),
//         imagesGridView(true)
//       ],
//     );
//   }

//   getError() {
//     return filerManagerController.error.value != ""
//         ? Container(
//             padding: const EdgeInsets.only(bottom: 10),
//             child: InfoWidget(
//               content: filerManagerController.error.value,
//               type: filerManagerController.isError.value == true
//                   ? AppString.error
//                   : AppString.success,
//             ),
//           )
//         : const SizedBox.shrink();
//   }

//   Widget app(context) {
//     return Scaffold(
//         appBar: AppBar(
//           title: Text(
//               bookingStatus != 'Confirmed' ? 'Edit Photos' : 'Upload Photos'),
//           centerTitle: false,
//           leading: backButton(context),
//         ),
//         body: Container(
//             padding: const EdgeInsets.only(
//               top: 20,
//               left: AlignmentConstants.horizontalPadding,
//               right: AlignmentConstants.horizontalPadding,
//             ),
//             color: ColorConsts.kBackgroundColor,
//             child: Obx(() => SingleChildScrollView(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       getError(),
//                       Padding(
//                         padding: const EdgeInsets.only(top: 10, bottom: 20),
//                         child: totalImages(),
//                       ),
//                       imagesGridView(false),
//                       AlignmentConstants().bottomPaddingConst(context)
//                     ],
//                   ),
//                 ))));
//   }

//   Widget totalImages() => Obx(() => Text(
//         '${filerManagerController.allFiles.length} Images total,${filerManagerController.pendingPhotos} uploading, ${filerManagerController.uploaded.value} uploaded',
//         style: WebStyles.h6(),
//       ));

//   Widget imagesGridView(isWeb) {
//     return Obx(() => GridView.builder(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: filerManagerController.allFiles.length + 1,
//           padding: const EdgeInsets.only(top: 10),
//           gridDelegate: //auto increase the main axis count
//               const SliverGridDelegateWithMaxCrossAxisExtent(
//             maxCrossAxisExtent: 300,
//             childAspectRatio: 1 / 1,
//             crossAxisSpacing: 20,
//             mainAxisSpacing: 20,
//           ),
//           itemBuilder: (context, index) {
//             if (index == 0) {
//               return uploadPhotosButton(context, isWeb);
//             }
//             return GestureDetector(
//               onTap: () {
//                 BookingImagePreviews().view(
//                   context: context,
//                   currentIndex: index - 1,
//                   isWeb: isWeb,
//                   isUser: false,
//                 );
//               },
//               child: filerManagerController.allFiles[index - 1]["isFile"] ==
//                       true
//                   ? fileShowWidget(
//                       url: filerManagerController.allFiles[index - 1]['url'],
//                       isLoading: filerManagerController.allFiles[index - 1]
//                           ['isLoading'],
//                       context: context,
//                       isWeb: isWeb)
//                   : webImage(
//                       filerManagerController.allFiles[index - 1]["url"]!,
//                     ),
//             );
//           },
//         ));
//   }

//   Widget fileShowWidget(
//       {String? url, context, required bool isLoading, required bool isWeb}) {
//     String filename = url!.split('/').last;

//     if (filename.contains('?')) {
//       filename = filename.split('?').first;
//     }
//     String fileType = filename.split('.').last;
//     //remove ?raw=1 from the end of filetypes if they exist
//     if (fileType.contains('?')) {
//       fileType = fileType.split('?').first;
//     }
//     return isLoading == false
//         ? Container(
//             decoration: BoxDecoration(
//               borderRadius:
//                   BorderRadius.circular(AlignmentConstants.borderRadius),
//             ),
//             child: ClipRRect(
//               borderRadius:
//                   BorderRadius.circular(AlignmentConstants.borderRadius),
//               child: kIsWeb
//                   ? Image.network(
//                       url,
//                       height: 130,
//                       width: double.infinity,
//                       fit: BoxFit.cover,
//                     )
//                   : Image.file(
//                       File(url),
//                       height: 130,
//                       width: double.infinity,
//                       fit: BoxFit.cover,
//                     ),
//             ),
//           )
//         : Stack(
//             children: [
//               ImageFiltered(
//                   imageFilter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
//                   child: Container(
//                     margin: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(
//                           AlignmentConstants.borderRadius),
//                     ),
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(
//                           AlignmentConstants.borderRadius),
//                       child: kIsWeb
//                           ? Image.network(
//                               url,
//                               height: double.infinity,
//                               width: double.infinity,
//                               fit: BoxFit.cover,
//                             )
//                           : Image.file(
//                               File(url),
//                               height: 130,
//                               width: double.infinity,
//                               fit: BoxFit.cover,
//                             ),
//                     ),
//                   )),
//               Positioned(
//                 left: 9,
//                 right: 9,
//                 bottom: 40,
//                 child: Column(
//                   children: [
//                     const Text(
//                       '533kb/2mb',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                           fontSize: 11,
//                           fontFamily: kFontFamily,
//                           fontWeight: FontWeight.w700,
//                           color: ColorConsts.kBackgroundColor),
//                     ),
//                     const SizedBox(
//                       height: 5,
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Container(
//                           width: 50,
//                           decoration: const BoxDecoration(
//                               color: ColorConsts.kBackgroundColor,
//                               borderRadius: BorderRadius.only(
//                                   topLeft: Radius.circular(
//                                       AlignmentConstants.borderRadius),
//                                   bottomLeft: Radius.circular(
//                                       AlignmentConstants.borderRadius))),
//                           padding: const EdgeInsets.symmetric(
//                             vertical: 4,
//                           ),
//                         ),
//                         Container(
//                           width: 50,
//                           decoration: BoxDecoration(
//                               color: ColorConsts.kBodyTextColor,
//                               borderRadius: const BorderRadius.only(
//                                   bottomRight: Radius.circular(
//                                       AlignmentConstants.borderRadius),
//                                   topRight: Radius.circular(
//                                       AlignmentConstants.borderRadius)),
//                               border: Border.all(
//                                   color: ColorConsts.kBodyTextColor)),
//                           padding: const EdgeInsets.symmetric(vertical: 3),
//                         )
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           );
//   }

//   Widget webImage(String image) {
//     String updatedUrl = image.replaceFirst(
//         "https://www.dropbox.com", "http://dl.dropboxusercontent.com");

//     return CachedNetworkImage(
//       imageUrl: updatedUrl,
//       placeholder: (context, url) => Shimmer.fromColors(
//         baseColor: ColorConsts.kCardsColor,
//         highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
//         child: Container(
//           decoration: BoxDecoration(
//             color: ColorConsts.kCardsColor,
//             borderRadius: BorderRadius.circular(10),
//           ),
//         ),
//       ),
//       imageBuilder: (context, imageProvider) => Container(
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(10),
//           image: DecorationImage(
//             image: imageProvider,
//             fit: BoxFit.cover,
//             opacity: 1,
//           ),
//         ),
//       ),
//       errorWidget: (context, url, error) => Container(
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(10),
//           color: Colors.grey[300],
//         ),
//         child: const Center(
//           child: Icon(
//             Icons.error,
//             color: Color.fromARGB(255, 18, 7, 7),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget uploadPhotosButton(context, isWeb) {
//     return GestureDetector(
//       onTap: () => photovaultController.uploadImages(context, bookingId),
//       child: SizedBox(
//         width: double.infinity,
//         child: DottedBorder(
//           color: ColorConsts.other,
//           radius: const Radius.circular(AlignmentConstants.borderRadius),
//           strokeWidth: 1,
//           dashPattern: [3, 5],
//           child: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 SvgPicture.asset(
//                   'assets/icons/add.svg',
//                   height: 26,
//                   fit: BoxFit.fitWidth,
//                   allowDrawingOutsideViewBox: true,
//                 ),
//                 const SizedBox(height: 10),
//                 Text('Upload photos',
//                     textAlign: TextAlign.center,
//                     style: AppStyles.body(
//                         color: ColorConsts.kHeadingsAndLogosColor)),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
