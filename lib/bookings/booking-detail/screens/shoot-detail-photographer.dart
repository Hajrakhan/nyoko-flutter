import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/photovault/file-manager-controller.dart';
import 'package:nyoko/bookings/reviews/reviews-controller.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/providers/photovault.dart';
import 'package:nyoko/providers/upload.dart';
import 'package:nyoko/screens/photoshootDetail/widgets/reused-widgets.dart';
import 'package:nyoko/bookings/photovault/upload.dart';
import 'package:nyoko/bookings/reviews/widgets/reviewCard.dart';
import 'package:nyoko/settings/profile/widgets/reviewSection.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

Widget deliverPhotos(bookingId, context) {
  PhotoshootController photoshootController = Get.find();
  PhotovaultController photovaultController = Get.find();
  BookingDetailController bookingDetailController = Get.find();

  var jobs = Provider.of<FileUploadProvider>(context, listen: false).jobs;
  bool isUploading = false;
  if (jobs.isNotEmpty) {
    Job? job = jobs.firstWhereOrNull((a) => a.bookingId == bookingId);
    isUploading = job != null ? job.uploading : false;
  }
  return SizedBox(
    width: MediaQuery.of(context).size.width,
    child: CommonWidgets.actionButton(
        title: 'Deliver Photos',
        icon: SvgPicture.asset(
          'assets/icons/deliver.svg',
          height: 20,
          fit: BoxFit.fitWidth,
          allowDrawingOutsideViewBox: true,
        ),
        color: Colors.green.withOpacity(0.8),
        onPressed: isUploading == true
            ? () {}
            : () {
                EasyLoading.show(status: 'Please wait...');
                Provider.of<PhotoVaultP>(context, listen: false)
                    .getDownloadLink(bookingId)
                    .then((value) => {
                          bookingDetailController
                              .updateBookingStatus(status: 'Delivered')
                              .then((value) => {
                                    EasyLoading.dismiss(),
                                    if (value == 400)
                                      {
                                        bookingDetailController.isError.value =
                                            true,
                                        bookingDetailController.error.value =
                                            'Please upload images before marking the job as done'
                                      }
                                    else
                                      {
                                        photovaultController
                                            .getDeliverables(bookingId),
                                        bookingDetailController.isError.value =
                                            false,
                                        bookingDetailController.error.value =
                                            "",
                                      }
                                  })
                        });
              }),
  );
}

Widget uploadPhotosButton(bookingStatus, bookingId, context) {
  PhotovaultController photovaultController = Get.find();
  return photovaultController.isLoading.value == true
      ? uploadButtonShimmer(context)
      : photovaultController.deliverables.isEmpty
          ? const Text(
              'No deliverables found',
              style: TextStyle(
                fontFamily: kFontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            )
          : FutureBuilder(
              future: photovaultController.getFiles(bookingId),
              builder: (context, snapshot) {
                return SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: CommonWidgets.actionButton(
                      fill: false,
                      title: bookingStatus != 'Confirmed'
                          ? 'Edit Photos'
                          : 'Upload Photos',
                      icon: SvgPicture.asset(
                        'assets/icons/upload.svg',
                        height: 20,
                        fit: BoxFit.fitWidth,
                        allowDrawingOutsideViewBox: true,
                      ),
                      color: ColorConsts.kHighlightColor,
                      onPressed: () {
                        PersistentNavBarNavigator.pushNewScreen(context,
                            screen: UploadManagerScreen(
                              bookingStatus: bookingStatus,
                              bookingId: int.parse(photovaultController
                                  .folderName!.folder!
                                  .split('/')[1]),
                              folderName:
                                  photovaultController.folderName!.folder ?? '',
                            ));
                      }),
                );
              });
}

//   if (photovault.deliverables
//       .where((element) => element.booking.id == bookingId)
//       .isEmpty) {
//     return SizedBox(
//       width: MediaQuery.of(context).size.width,
//       //show an error message
//       child: const Text(
//         'There is a error with this booking please contact support',
//         style: TextStyle(
//           fontFamily: kFontFamily,
//           fontSize: 16,
//           color: Colors.red,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   } else {
//   }
// });
