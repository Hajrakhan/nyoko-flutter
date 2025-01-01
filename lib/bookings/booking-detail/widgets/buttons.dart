import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/screens/create-booking-web.dart';
import 'package:nyoko/bookings/create-booking/screens/revise-booking.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/bookings/photovault/file-manager-controller.dart';
import 'package:nyoko/bookings/photovault/screens/external-linkk-screen.dart';
import 'package:nyoko/bookings/photovault/screens/upload.dart';
import 'package:nyoko/bookings/photovault/screens/viewPhotos.dart';
import 'package:path/path.dart';
import 'package:shimmer/shimmer.dart';
import 'package:nyoko/Utils/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/random.dart' as js;

class BookingButtons {
  uploadPhotos(context, isWeb) {
    PhotovaultController photovaultController = Get.find();
    BookingDetailController bookingDetailController = Get.find();

    return Obx(() => Expanded(
        child: photovaultController.isLoading.value == true
            ? BookingButtons().uploadButtonShimmer(context)
            : BookingDetailWidgets.actionButton(
                isWeb: isWeb,
                fill: false,
                title: bookingDetailController.bookingStatus != 'Confirmed'
                    ? 'Edit Photos'
                    : 'Upload Photos',
                icon: SvgPicture.asset(
                  'assets/icons/upload.svg',
                  height: 20,
                  fit: BoxFit.fitWidth,
                  allowDrawingOutsideViewBox: true,
                  colorFilter: const ColorFilter.mode(
                      ColorConsts.kHighlightColor, BlendMode.srcATop),
                ),
                color: ColorConsts.kHighlightColor,
                onPressed: () {
                  String bookingId = encodeBookingId(
                      bookingDetailController.bookingId.toString());
                  final currentPath = GoRouter.of(context)
                      .routerDelegate
                      .currentConfiguration
                      .fullPath
                      .replaceFirst(':id', bookingId);

                  if (isWeb) {
                    GoRouter.of(context).push(
                        '$currentPath/upload-screen/$bookingId/${encodeBookingId(bookingDetailController.bookingStatus)}');
                  } else {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => UploadManagerScreen(
                              bookingStatus:
                                  bookingDetailController.bookingStatus,
                              bookingId: int.parse(photovaultController
                                  .folderName!.folder!
                                  .split('/')[1]),
                            )));
                  }
                },
              )));
  }

  attachLink(bookingStatus, bookingId, context, isWeb) {
    return Expanded(
        child: BookingDetailWidgets.actionButton(
      icon: const Icon(Icons.visibility,
          color: ColorConsts.kAuthButtonColor, size: 20),
      isWeb: isWeb,
      fill: false,
      title: 'Attach Link',
      color: ColorConsts.kBodyTextColor,
      onPressed: () => BookingDetailWidgets.attachALinkPopup(
          isWeb, context, bookingId, bookingStatus),
    ));
  }

  Widget uploadButtonShimmer(context) => Shimmer.fromColors(
        baseColor: Colors.grey.withOpacity(0.5),
        highlightColor: Colors.grey.withOpacity(0.3),
        child: Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: ColorConsts.kCardsColor,
          ),
        ),
      );

  Widget viewButton(context, isWeb, bookingId) => Expanded(
        child: BookingDetailWidgets.actionButton(
            fill: false,
            isWeb: isWeb,
            title: "View Photos",
            icon: const Icon(Icons.visibility,
                color: ColorConsts.kHighlightColor, size: 20),
            color: ColorConsts.kHighlightColor,
            onPressed: () {
              if (isWeb) {
                GoRouter.of(context).go(
                    '/${AppRoutes.viewPhotosScreenWeb}/${encodeBookingId(bookingId.toString())}');
              } else {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => ViewPhotosScreen(
                          bookingId: bookingId,
                        )));
              }
            }),
      );
  Widget downloadButton(context, bookingid, isWeb) {
    PhotovaultController photovaultController = Get.find();

    return Expanded(
      child: BookingDetailWidgets.actionButton(
          isWeb: isWeb,
          title: "Download Photos",
          fill: false,
          icon: SvgPicture.asset(
            'assets/icons/download.svg',
            height: 20,
            width: 20,
            color: ColorConsts.kAcceptButtonColor,
          ),
          color: const Color(0xff34C759),
          onPressed: () {
            if (kIsWeb) {
              js.WebFunctions().downloadImagesWeb(
                  bookingid, photovaultController.folderName);
            } else {
              Platform.isIOS
                  ? photovaultController.downloadImagesIOS(bookingid)
                  : photovaultController.downloadImages(bookingid);
            }
          }),
    );
  }

  Widget seeLinkedPhotos(context, isWeb) {
    PhotovaultController photovaultController = Get.find();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(children: [
        Expanded(
          child: BookingDetailWidgets.actionButton(
              title: "See Linked Photos",
              isWeb: isWeb,
              fill: false,
              icon: const Icon(Icons.link,
                  color: ColorConsts.kExtraColor, size: 15),
              color: ColorConsts.kExtraColor,
              onPressed: () {
                if (kIsWeb) {
                  try {
                    js.WebFunctions().open(photovaultController.folderName!
                        .externalLink!); // js.context.callMethod('open',
                    // [photovaultController.folderName!.externalLink]);
                  } catch (e) {
                    showSnackBar("Unable to open this link, Invalid url", false,
                        context);
                  }
                } else {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => ExternalLinkScreen(
                          photovaultController.folderName!.externalLink!)));
                }
              },
              icon2: InkWell(
                  child: const Icon(
                    Icons.content_copy,
                    size: 15,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(
                        text: photovaultController.folderName!.externalLink!));
                    showSnackBar("Copied to Clipboard!", true, context);
                  })),
        ),
      ]),
    );
  }

  Widget completeButton(context) {
    BookingDetailController bookingDetailController = Get.find();

    return buttonCustom(
        title: 'Complete Photoshoot',
        onPressed: () {
          bookingDetailController.updateBookingStatus(
              status: 'Completed', context: context);
        },
        context: context);
  }

  Widget deliverPhotos(bookingId, context, isWeb) {
    FileManagerController filerManagerController = Get.find();
    PhotovaultController photovaultController = Get.find();
    BookingDetailController bookingDetailController = Get.find();

    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: BookingDetailWidgets.actionButton(
          isWeb: isWeb,
          title: 'Deliver Photos',
          icon: SvgPicture.asset(
            'assets/icons/deliver.svg',
            height: 20,
            fit: BoxFit.fitWidth,
            allowDrawingOutsideViewBox: true,
          ),
          color: Colors.green.withOpacity(0.8),
          onPressed: () {
            if (photovaultController.linkController.value.text != "" ||
                photovaultController.folderName!.totalFiles != 0) {
              EasyLoading.show(status: 'Please wait...');
              photovaultController.getDownloadLink(bookingId).then((value) => {
                    bookingDetailController
                        .updateBookingStatus(
                            status: 'Delivered', context: context)
                        .then((value) => {
                              EasyLoading.dismiss(),
                              if (value == 400)
                                {
                                  bookingDetailController.isError.value = true,
                                  bookingDetailController.error.value =
                                      'Please upload images before marking the job as done'
                                }
                              else
                                {
                                  photovaultController
                                      .getDeliverables(bookingId),
                                  bookingDetailController.isError.value = false,
                                  bookingDetailController.error.value = "",
                                }
                            })
                  });
            } else if ((filerManagerController.jobs.isEmpty ||
                filerManagerController.jobs
                        .firstWhereOrNull((a) => a.bookingId == bookingId) ==
                    null)) {
              showSnackBar(
                  'Please upload images before marking the job as done',
                  false,
                  context);
            } else if (filerManagerController.jobs
                    .firstWhereOrNull((a) => a.bookingId == bookingId)!
                    .uploading ==
                true) {
              showSnackBar('Images uploading', false, context);
            } else {
              EasyLoading.show(status: 'Please wait...');
              photovaultController.getDownloadLink(bookingId).then((value) => {
                    bookingDetailController
                        .updateBookingStatus(
                            status: 'Delivered', context: context)
                        .then((value) => {
                              EasyLoading.dismiss(),
                              if (value == 400)
                                {
                                  bookingDetailController.isError.value = true,
                                  bookingDetailController.error.value =
                                      'Please upload images before marking the job as done'
                                }
                              else
                                {
                                  photovaultController
                                      .getDeliverables(bookingId),
                                  bookingDetailController.isError.value = false,
                                  bookingDetailController.error.value = "",
                                }
                            })
                  });
            }
          }),
    );
  }

  Widget acceptButton(bookingid, isWeb) {
    BookingDetailController bookingDetailController = Get.find();

    PhotovaultController photovaultController = Get.find();

    return Expanded(
      child: BookingDetailWidgets.actionButton(
          isWeb: isWeb,
          title: 'Accept',
          icon: const Icon(Icons.check_circle_outline,
              color: ColorConsts.kAcceptButtonColor),
          color: const Color.fromRGBO(52, 199, 89, 1),
          onPressed: () async {
            EasyLoading.show(status: 'Confirming your booking...');
            int status = await bookingDetailController.updateBookingStatus(
                status: 'Confirmed', context: context);
            if (status == 200) {
              photovaultController.getDeliverables(bookingid);
            } else if (status == 406) {
              bookingDetailController.isError.value = true;
              bookingDetailController.error.value =
                  'You have already confirmed a booking at this time and slot';
            } else {
              bookingDetailController.isError.value = true;
              bookingDetailController.error.value = 'Failed to update status';
            }
          }),
    );
  }

  Widget cancelButton(isWeb) {
    BookingDetailController bookingDetailController = Get.find();

    return Expanded(
      child: BookingDetailWidgets.actionButton(
          title: 'Cancel',
          isWeb: isWeb,
          icon: const Icon(Icons.cancel_outlined,
              color: ColorConsts.kCancelButtonColor),
          color: ColorConsts.kCancelButtonColor,
          onPressed: () {
            EasyLoading.show(status: 'Cancelling your booking...');

            bookingDetailController
                .updateBookingStatus(status: 'Cancelled', context: context)
                .then((status) {
              if (status == 200) {
                EasyLoading.dismiss();
              } else if (status == 406) {
                EasyLoading.dismiss();

                bookingDetailController.isError.value = true;
                bookingDetailController.error.value =
                    'You have already confirmed a booking at this time and slot';
              } else {
                EasyLoading.showError('Failed to update status');
              }
            });
          }),
    );
  }

  Widget withdrawButton(context, isWeb) {
    BookingDetailController bookingDetailController = Get.find();

    return SizedBox(
        width: MediaQuery.of(context).size.width,
        child: BookingDetailWidgets.actionButton(
            title: 'Withdraw Booking Request',
            isWeb: isWeb,
            icon: SvgPicture.asset(
              'assets/icons/withdraw.svg',
              height: 20,
              width: 20,
              color: ColorConsts.kCancelButtonColor,
            ),
            color: ColorConsts.kCancelButtonColor,
            onPressed: () {
              bookingDetailController.updateBookingStatus(
                  status: 'Withdrawn', context: context);
            }));
  }

  Widget reviseButton(context, isWeb) {
    BookingDetailController bookingDetailController = Get.find();

    return SizedBox(
        width: MediaQuery.of(context).size.width,
        child: BookingDetailWidgets.actionButton(
            isWeb: isWeb,
            title: 'Revise Booking Request',
            icon: const Icon(
              Icons.edit,
              color: ColorConsts.kExtraColor,
            ),
            color: ColorConsts.kExtraColor,
            onPressed: () {
              CreateBookingController createBookingController =
                  Get.put(CreateBookingController());
              createBookingController
                  .initialize(bookingDetailController.selectedBooking!.value);
              if (isWeb) {
                return CreateBookingWidgets().reviseBooking(
                    context: context,
                    chatId: null,
                    bookingModel:
                        bookingDetailController.selectedBooking!.value);
              } else {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => ReviseBookingScreen(
                        chatId: null,
                        bookingModel:
                            bookingDetailController.selectedBooking!.value)));
              }
            }));
  }

  Widget buttonShimmer(context) => Shimmer.fromColors(
        baseColor: Colors.grey.withOpacity(0.5),
        highlightColor: Colors.grey.withOpacity(0.3),
        child: Container(
          height: 50,
          margin: const EdgeInsets.only(right: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: ColorConsts.kCardsColor,
          ),
        ),
      );
}
