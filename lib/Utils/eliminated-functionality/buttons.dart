//UPLOAD PHOTOS BUTTON removed from lib/bookings/booking-detail/widgets/buttons.dart

// uploadPhotos(context, isWeb) {
//     PhotovaultController photovaultController = Get.find();
//     BookingDetailController bookingDetailController = Get.find();

//     return Obx(() => Expanded(
//         child: photovaultController.isLoading.value == true
//             ? BookingButtons().uploadButtonShimmer(context)
//             : BookingDetailWidgets.actionButton(
//                 isWeb: isWeb,
//                 fill: false,
//                 title: bookingDetailController.bookingStatus != 'Confirmed'
//                     ? 'Edit Photos'
//                     : 'Upload Photos',
//                 icon: SvgPicture.asset(
//                   'assets/icons/upload.svg',
//                   height: 20,
//                   fit: BoxFit.fitWidth,
//                   allowDrawingOutsideViewBox: true,
//                   colorFilter: const ColorFilter.mode(
//                       ColorConsts.kHighlightColor, BlendMode.srcATop),
//                 ),
//                 color: ColorConsts.kHighlightColor,
//                 onPressed: () {
//                   String bookingId = encodeBookingId(
//                       bookingDetailController.bookingId.toString());
//                   final currentPath = GoRouter.of(context)
//                       .routerDelegate
//                       .currentConfiguration
//                       .fullPath
//                       .replaceFirst(':id', bookingId);

//                   if (isWeb) {
//                     GoRouter.of(context).push(
//                         '$currentPath/upload-screen/$bookingId/${encodeBookingId(bookingDetailController.bookingStatus)}');
//                   } else {
//                     Navigator.of(context).push(MaterialPageRoute(
//                         builder: (context) => UploadManagerScreen(
//                               bookingStatus:
//                                   bookingDetailController.bookingStatus,
//                               bookingId: int.parse(photovaultController
//                                   .folderName!.folder!
//                                   .split('/')[1]),
//                             )));
//                   }
//                 },
//               )));
//   }

//DOWNLOAD BUTTON
// Widget downloadButton(context, bookingid, isWeb) {
//   PhotovaultController photovaultController = Get.find();

//   return Expanded(
//     child: BookingDetailWidgets.actionButton(
//         isWeb: isWeb,
//         title: "Download Photos",
//         fill: false,
//         icon: SvgPicture.asset(
//           'assets/icons/download.svg',
//           height: 20,
//           width: 20,
//           color: ColorConsts.kAcceptButtonColor,
//         ),
//         color: const Color(0xff34C759),
//         onPressed: () {
//           if (kIsWeb) {
//             js.WebFunctions().downloadImagesWeb(
//                 bookingid, photovaultController.folderName);
//           } else {
//             Platform.isIOS
//                 ? photovaultController.downloadImagesIOS(bookingid)
//                 : photovaultController.downloadImages(bookingid);
//           }
//         }),
//   );
// }

///UPLOAD BUTTON LOADING SHIMMER
// Widget uploadButtonShimmer(context) => Shimmer.fromColors(
//     baseColor: Colors.grey.withOpacity(0.5),
//     highlightColor: Colors.grey.withOpacity(0.3),
//     child: Container(
//       width: MediaQuery.of(context).size.width,
//       padding: const EdgeInsets.all(10),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(10),
//         color: ColorConsts.kCardsColor,
//       ),
//     ),
//   );

// DELIVER BOOKING CODE WHEN UPLOAD PHOTOS WHERE ALSO IMPLEMENTED.
//  Widget deliverPhotos(bookingId, context, isWeb) {
//     FileManagerController filerManagerController = Get.find();
//     PhotovaultController photovaultController = Get.find();
//     BookingDetailController bookingDetailController = Get.find();

//     return SizedBox(
//       width: MediaQuery.of(context).size.width,
//       child: BookingDetailWidgets.actionButton(
//           isWeb: isWeb,
//           title: 'Deliver Photos',
//           icon: SvgPicture.asset(
//             'assets/icons/deliver.svg',
//             height: 20,
//             fit: BoxFit.fitWidth,
//             allowDrawingOutsideViewBox: true,
//           ),
//           color: Colors.green.withOpacity(0.8),
//           onPressed: () {
//             if (photovaultController.linkController.value.text != "" ||
//                 photovaultController.folderName!.totalFiles != 0) {
//               EasyLoading.show(status: 'Please wait...');
//               photovaultController.getDownloadLink(bookingId).then((value) => {
//                     bookingDetailController
//                         .updateBookingStatus(
//                             status: 'Delivered', context: context)
//                         .then((value) => {
//                               EasyLoading.dismiss(),
//                               if (value == 400)
//                                 {
//                                   bookingDetailController.isError.value = true,
//                                   bookingDetailController.error.value =
//                                       'Please upload images before marking the job as done'
//                                 }
//                               else
//                                 {
//                                   photovaultController
//                                       .getDeliverables(bookingId),
//                                   bookingDetailController.isError.value = false,
//                                   bookingDetailController.error.value = "",
//                                 }
//                             })
//                   });
//             } else if ((filerManagerController.jobs.isEmpty ||
//                 filerManagerController.jobs
//                         .firstWhereOrNull((a) => a.bookingId == bookingId) ==
//                     null)) {
//               showSnackBar(
//                   'Please upload images before marking the job as done',
//                   false,
//                   context);
//             } else if (filerManagerController.jobs
//                     .firstWhereOrNull((a) => a.bookingId == bookingId)!
//                     .uploading ==
//                 true) {
//               showSnackBar('Images uploading', false, context);
//             } else {
//               EasyLoading.show(status: 'Please wait...');
//               photovaultController.getDownloadLink(bookingId).then((value) => {
//                     bookingDetailController
//                         .updateBookingStatus(
//                             status: 'Delivered', context: context)
//                         .then((value) => {
//                               EasyLoading.dismiss(),
//                               if (value == 400)
//                                 {
//                                   bookingDetailController.isError.value = true,
//                                   bookingDetailController.error.value =
//                                       'Please upload images before marking the job as done'
//                                 }
//                               else
//                                 {
//                                   photovaultController
//                                       .getDeliverables(bookingId),
//                                   bookingDetailController.isError.value = false,
//                                   bookingDetailController.error.value = "",
//                                 }
//                             })
//                   });
//             }
//           }),
//     );
//   }

//REMOVED FROM VIEWPHOTOS AND DOWNLOAD
// viewPhotosAndDownload() {
//   if (photovaultController.folderName!.totalFiles! > 0)
//     Row(mainAxisAlignment: MainAxisAlignment.center, children: [
//       Container(
//         width: isWeb!
//             ? ActionButtons().getButtonWidth(context)
//             : MediaQuery.of(context).size.width * 0.88,
//         child: Row(
//           children: [
//             BookingButtons().viewButton(context, isWeb, bookingid),
//             const SizedBox(
//               width: 10,
//             ),
//             BookingButtons().downloadButton(context, bookingid, isWeb),
//           ],
//         ),
//       ),
//     ]);
// }

// Widget viewButton(context, isWeb, bookingId) => Expanded(
//         child: BookingDetailWidgets.actionButton(
//             fill: false,
//             isWeb: isWeb,
//             title: "View Photos",
//             icon: const Icon(Icons.visibility,
//                 color: ColorConsts.kHighlightColor, size: 20),
//             color: ColorConsts.kHighlightColor,
//             onPressed: () {
//               String bookingId1 = encodeBookingId(bookingId.toString());
//               final currentPath = GoRouter.of(context)
//                   .routerDelegate
//                   .currentConfiguration
//                   .fullPath
//                   .replaceFirst(':id', bookingId1);
//               GoRouter.of(context)
//                   .go('$currentPath/${AppRoutes.viewPhotosScreen}/$bookingId1');
//             }),
      // );
