import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/eliminated-functionality/photovault-controller.dart';
import 'package:nyoko/Utils/eliminated-functionality/upload.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/action_widgets.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/screens/create-booking-widgets.dart';
import 'package:nyoko/bookings/create-booking/screens/revise-booking.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/bookings/photovault/screens/external-linkk-screen.dart';
import 'package:path/path.dart';
import 'package:shimmer/shimmer.dart';
import 'package:nyoko/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/random.dart' as js;

class BookingButtons {
  attachLink(bookingStatus, bookingId, context, isWeb) {
    BookingDetailController bookingDetailController = Get.find();
    if (bookingDetailController.isLinkLoading.value == true) {
      return Expanded(child: BookingButtons().buttonShimmer(context));
    } else {
      return Obx(() => Expanded(
              child: BookingDetailWidgets.actionButton(
            icon: const Icon(Icons.visibility_outlined,
                color: ColorConsts.kAcceptButtonColor, size: 20),
            isWeb: isWeb,
            fill: bookingDetailController.linkController.value.text == ""
                ? true
                : false,
            title: bookingDetailController.linkController.value.text == ''
                ? 'Attach Link'
                : 'Link Attached',
            color: Colors.green.withOpacity(0.8),
            onPressed: () => BookingDetailWidgets.attachALinkPopup(
                isWeb, context, bookingId, bookingStatus),
          )));
    }
  }

  // /UPLOAD BUTTON LOADING SHIMMER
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

  Widget seeLinkedPhotosButton(context, isWeb) {
    BookingDetailController bookingDetailController = Get.find();
    return BookingDetailWidgets.actionButton(
        title: "See Linked Photos",
        isWeb: isWeb,
        fill: true,
        icon: const Icon(Icons.link_outlined,
            color: ColorConsts.kHighlightColor, size: 15),
        color: ColorConsts.kHighlightColor.withOpacity(0.8),
        onPressed: () {
          if (kIsWeb) {
            try {
              js.WebFunctions()
                  .open(bookingDetailController.folderName!.externalLink!);
            } catch (e) {
              showSnackBar(ValidationErrors.invalidUrl, false, context);
            }
          } else {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => ExternalLinkScreen(
                    bookingDetailController.folderName!.externalLink!)));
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
                  text: bookingDetailController.folderName!.externalLink!));
              showSnackBar(SuccessMessage.copiedToClipboard, true, context);
            }));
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
    BookingDetailController bookingDetailController = Get.find();

    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: BookingDetailWidgets.actionButton(
          isWeb: isWeb,
          title: 'Deliver Photos',
          icon: SvgPicture.asset(
            AppIcons.deliverIcon,
            height: 20,
            fit: BoxFit.fitWidth,
            allowDrawingOutsideViewBox: true,
          ),
          color: Colors.green.withOpacity(0.8),
          onPressed: () async {
            int? value = await bookingDetailController.updateBookingStatus(
                status: 'Delivered', context: context);
            if (value == 400) {
              print("hey there");
              bookingDetailController.isError.value = true;
              bookingDetailController.error.value =
                  SystemErrorMessages.attachLinkBeforeDelivery;
              bookingDetailController.yourScrollController.animateTo(
                0.0,
                duration: const Duration(seconds: 1),
                curve: Curves.easeInOut,
              );
            } else {
              bookingDetailController.isError.value = false;
              bookingDetailController.error.value = "";
            }
          }),
    );
  }

  Widget acceptButton(bookingid, isWeb, context) {
    BookingDetailController bookingDetailController = Get.find();

    return Expanded(
      child: BookingDetailWidgets.actionButton(
          isWeb: isWeb,
          title: 'Accept',
          icon: const Icon(Icons.check_circle_outline,
              color: ColorConsts.kAcceptButtonColor),
          color: const Color.fromRGBO(52, 199, 89, 1),
          onPressed: () async {
            int status = await bookingDetailController.updateBookingStatus(
                status: 'Confirmed', context: context);
            if (status == 200) {
            } else if (status == 406) {
              bookingDetailController.isError.value = true;
              bookingDetailController.error.value =
                  SystemErrorMessages.bookingAlreadyConfirmed;
            } else {
              bookingDetailController.isError.value = true;
              bookingDetailController.error.value =
                  SystemErrorMessages.failedToUpdateStatus;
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
            bookingDetailController
                .updateBookingStatus(status: 'Cancelled', context: context)
                .then((status) {
              if (status == 200) {
                EasyLoading.dismiss();
              } else if (status == 406) {
                EasyLoading.dismiss();

                bookingDetailController.isError.value = true;
                bookingDetailController.error.value =
                    SystemErrorMessages.bookingAlreadyConfirmed;
              } else {
                EasyLoading.showError(SystemErrorMessages.failedToUpdateStatus);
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
        baseColor: ColorConsts.kBackgroundColor,
        highlightColor: ColorConsts.kBodyTextColor,
        child: Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: ColorConsts.kBackgroundColor,
          ),
        ),
      );

//REMOVED FROM VIEWPHOTOS AND DOWNLOAD
  viewPhotosAndDownload(isWeb, context, bookingid) {
    BookingDetailController bookingDetailController = Get.find();

    return Obx(() => bookingDetailController.isLinkLoading.value == true
        ? SizedBox()
        : bookingDetailController.folderName!.totalFiles! > 0
            ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  width: isWeb!
                      ? ActionButtons().getButtonWidth(context)
                      : MediaQuery.of(context).size.width * 0.88,
                  child: Row(
                    children: [
                      BookingButtons().viewButton(context, isWeb, bookingid),
                      const SizedBox(
                        width: 10,
                      ),
                      BookingButtons()
                          .downloadButton(context, bookingid, isWeb),
                    ],
                  ),
                ),
              ])
            : SizedBox());
  }

  Widget viewButton(context, isWeb, bookingId) => Expanded(
        child: BookingDetailWidgets.actionButton(
            fill: false,
            isWeb: isWeb,
            title: "View Photos",
            icon: const Icon(Icons.visibility,
                color: ColorConsts.kHighlightColor, size: 20),
            color: ColorConsts.kHighlightColor,
            onPressed: () {
              String bookingId1 = encodeBookingId(bookingId.toString());
              final currentPath = GoRouter.of(context)
                  .routerDelegate
                  .currentConfiguration
                  .fullPath
                  .replaceFirst(':id', bookingId1);
              GoRouter.of(context)
                  .go('$currentPath/${AppRoutes.viewPhotosScreen}/$bookingId1');
            }),
      );

  //DOWNLOAD BUTTON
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
}
