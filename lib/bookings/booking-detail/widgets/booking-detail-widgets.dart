import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/functions/parse_error.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/Utils/text_consts/photoshoot_detail_action_text.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/Utils/eliminated-functionality/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/action_widgets.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/create-booking/widgets/location-view-screen.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/screens/add-review-section.dart';
import 'package:nyoko/settings/widgets/buttons.dart';
import 'package:nyoko/splash/auth_controller.dart';
import '../../../settings/profile/widgets/inpurfeild.dart';

import 'package:nyoko/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/random.dart' as js;

class BookingDetailWidgets {
  static Widget errorCard() {
    BookingDetailController bookingDetailController = Get.find();

    return Obx(() => bookingDetailController.error.value != ""
        ? Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: InfoWidget(
              content: bookingDetailController.error.value,
              type: bookingDetailController.isError.value == true
                  ? AppString.error
                  : AppString.success,
            ),
          )
        : const SizedBox.shrink());
  }

  Widget topCard({context, bool? isWeb}) {
    BookingDetailController bookingDetailController = Get.find();

    return Container(
      padding: EdgeInsets.symmetric(vertical: isWeb! ? 10 : 15, horizontal: 15),
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          bookingDetailController.profilePicture == ''
              ? defaultUserIcon()
              : InkWell(
                  onTap: () => openPhotogrpapherProfile(
                      bookingDetailController.userId.toString(), context,
                      photoshootdetailId:
                          bookingDetailController.selectedBooking!.value.id!),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: ColorConsts.kCardsColor,
                    child: ClipOval(
                      child: imageLoader(
                        bookingDetailController.profilePicture!,
                        width: 80,
                        height: 80,
                      ),
                    ),
                  ),
                ),
          const SizedBox(width: 11),
          bookingDetailHeader(context)
        ],
      ),
    );
  }

  openPhotogrpapherProfile(String userId, context, {int? photoshootdetailId}) {
    String path =
        "${AppRoutes.photographerProfileScreen}/${encodeBookingId(userId)}";
    if (kIsWeb) {
      js.WebFunctions().open(
        '/home/$path',
      );
    } else {
      var currentPath = GoRouter.of(context)
          .routerDelegate
          .currentConfiguration
          .fullPath
          .replaceFirst(':id', encodeBookingId(photoshootdetailId.toString()));
      print(currentPath);

      GoRouter.of(context).go('$currentPath/$path');
    }
  }

  openPackageDetailScreen(
    String packagedetailId,
    context,
  ) {
    String path =
        "${AppRoutes.packagesDetailScreen}/${encodeBookingId(packagedetailId)}";
    if (kIsWeb) {
      js.WebFunctions().open(
        '/home/$path',
      );
    } else {
      var currentPath = GoRouter.of(context)
          .routerDelegate
          .currentConfiguration
          .fullPath
          .replaceFirst(':id', encodeBookingId("".toString()));
      print(currentPath);

      GoRouter.of(context).go('$currentPath/$path');
    }
  }

  Widget bookingDetailHeader(context) {
    BookingDetailController bookingDetailController = Get.find();

    return Flexible(
      fit: FlexFit.loose,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            maxLines: 6,
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
            text: TextSpan(children: [
              TextSpan(
                  text: 'Photoshoot with ',
                  style: AppStyles.bodyLarge(lineHeight: 1)),
              TextSpan(
                  text: bookingDetailController.name,
                  style: AppStyles.bodyLargeBold(),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () => openPhotogrpapherProfile(
                        bookingDetailController.userId.toString(), context,
                        photoshootdetailId: bookingDetailController
                            .selectedBooking!.value.id!)),
            ], style: AppStyles.bodyLargeBold()),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  static Widget dateTimeDurationCard(context, isWeb, width) {
    BookingDetailController bookingDetailController = Get.find();

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding:
              EdgeInsets.only(top: isWeb ? 10 : 22, bottom: isWeb ? 10 : 22),
          child: BookingDetailCommonWidgets.smallHeading(
              AppString.dateTimeAndDuration),
        ),
        SizedBox(
          width: width,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BookingDetailCommonWidgets.card(
                  isWeb: isWeb,
                  text: bookingDetailController.date,
                  icon: Icons.timelapse_outlined,
                  width: width),
              SizedBox(width: isWeb ? 70 : 15),
              BookingDetailCommonWidgets.card(
                  text: bookingDetailController.time,
                  isWeb: isWeb,
                  icon: Icons.calendar_today_outlined,
                  width: width),
              SizedBox(width: isWeb ? 70 : 15),
              BookingDetailCommonWidgets.card(
                  text: bookingDetailController.duration,
                  isWeb: isWeb,
                  icon: Icons.access_time_outlined,
                  width: width),
            ],
          ),
        ),
      ],
    );
  }

  static Widget locationWidget(context, isWeb) {
    BookingDetailController bookingDetailController = Get.find();
    final yourScrollController = ScrollController();

    return InkWell(
      onTap: () {
        if (isWeb) {
          showDialog(
              context: context,
              builder: (context) {
                return CustomDialog(
                    widget: Padding(
                        padding: const EdgeInsets.only(top: 40.0),
                        child: RawScrollbar(
                            thumbColor: ColorConsts.kCardsColor,
                            radius: const Radius.circular(20),
                            thumbVisibility: true,
                            controller: yourScrollController,
                            thickness: 10,
                            trackVisibility: true,
                            child: SingleChildScrollView(
                                controller: yourScrollController,
                                child: Padding(
                                    padding:
                                        EdgeInsets.only(left: 15, right: 15),
                                    child: MapViewWidget(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.5,
                                      width: MediaQuery.of(context).size.width *
                                          0.4,
                                      myLocation: LatLng(
                                          double.parse(bookingDetailController
                                              .selectedBooking!.value.lat!),
                                          double.parse(bookingDetailController
                                              .selectedBooking!.value.lng!)),
                                    ))))),
                    width: MediaQuery.of(context).size.width * 0.4);
              });
        } else {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => MapViewScreen(
                    myLocation: LatLng(
                        double.parse(bookingDetailController
                            .selectedBooking!.value.lat!),
                        double.parse(bookingDetailController
                            .selectedBooking!.value.lng!)),
                  )));
        }
      },
      child: BookingDetailCommonWidgets.headingAndText(
          isWeb: isWeb,
          heading: 'LOCATION',
          context: context,
          icon: const Icon(
            Icons.location_on_outlined,
            size: 20,
            color: ColorConsts.kCancelButtonColor,
          ),
          bodyText: bookingDetailController.location),
    );
  }

  static Widget description(isWeb, context) {
    BookingDetailController bookingDetailController = Get.find();

    return BookingDetailCommonWidgets.headingAndText(
        isWeb: isWeb,
        heading: 'DESCRIPTION',
        context: context,
        icon: null,
        bodyText: bookingDetailController.selectedBooking!.value.about!);
  }

  static Widget paymentMethod(isWeb, context) =>
      BookingDetailCommonWidgets.headingAndText(
          isWeb: isWeb,
          heading: 'PAYMENT METHOD',
          context: context,
          icon: Icon(Icons.payments_outlined,
              color: ColorConsts.kAcceptButtonColor.withOpacity(0.5)),
          bodyText: 'Cash');

  static Widget statusCard() {
    BookingDetailController bookingDetailController = Get.find();

    return Obx(() => Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: ColorConsts.kCardsColor,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 22),
                    child: BookingDetailCommonWidgets.smallHeading(
                        'BOOKING STATUS'),
                  ),
                  BookingDetailCommonWidgets.statusWidget(
                      bookingDetailController
                          .selectedBooking!.value.bookingStatus!.name)
                ],
              ),
              Text(
                  AuthController().isVerifiedPhotographer
                      ? '${statusGuidesPhotographer.firstWhere((element) => element['status'] == bookingDetailController.selectedBooking!.value.bookingStatus?.name)['description']}'
                      : '${statusGuidesUser.firstWhere((element) => element['status'] == bookingDetailController.selectedBooking!.value.bookingStatus?.name)['description']}',
                  style:
                      AppStyles.smallBody(ColorConsts.kHeadingsAndLogosColor))
            ],
          ),
        ));
  }

  static Widget actionButton(
      {required String title,
      bool? isWeb = false,
      bool? fill,
      Widget? icon,
      Widget? icon2,
      required Color color,
      bool disabled = false,
      double horizontalPadding = 20,
      required Function onPressed}) {
    return ElevatedButton.icon(
      onPressed: () async => onPressed(),
      icon: icon!,
      label: icon2 == null
          ? FittedBox(
              fit: BoxFit.fitWidth,
              child: Text(title, style: AppStyles.mediumSemiBoldBody()))
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text(title, style: AppStyles.bodySemiBold()), icon2],
            ),
      style: ElevatedButton.styleFrom(
        backgroundColor: fill == false
            ? ColorConsts.kBackgroundColor
            : color.withOpacity(0.22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(7),
          side: BorderSide(
            color: disabled ? Colors.grey : color,
          ),
        ),
        padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding, vertical: isWeb == true ? 20 : 10),
      ),
    );
  }

  static Widget? reviewWidget() {
    BookingDetailController bookingDetailController = Get.find();

    if (bookingDetailController.bookingStatus == 'Completed' &&
        bookingDetailController.dispute == false) {
      return addReviewScreen();
    } else {
      return SizedBox();
    }
  }

  static attachALinkPopup(isWeb, context, bookingId, bookingStatus) {
    if (!isWeb) {
      showModalBottomSheet(
          isScrollControlled: true,
          context: context,
          backgroundColor: ColorConsts.kCardsColor,
          constraints: const BoxConstraints(),
          shape: const RoundedRectangleBorder(
            // <-- SEE HERE
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          builder: (context1) {
            return Container(
                decoration: const BoxDecoration(
                  color: ColorConsts.kCardsColor,
                  borderRadius: BorderRadius.all(
                    Radius.circular(20),
                  ),
                ),
                padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                    left: 20,
                    right: 20),
                width: MediaQuery.of(context).size.width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        alignment: Alignment.center,
                        padding: EdgeInsets.only(top: 7),
                        width: 40,
                        child: const Divider(
                            thickness: 5, color: ColorConsts.other),
                      ),
                    ),
                    attachALinkWidget(
                        context, bookingId, bookingStatus, isWeb, context),
                    AlignmentConstants().bottomPaddingConst(context1)
                  ],
                ));
          });
    } else {
      return showDialog(
          context: context,
          builder: (contexte) {
            return CustomDialog(
                width: MediaQuery.of(context).size.width * 0.3,
                widget: attachALinkWidget(
                    contexte, bookingId, bookingStatus, isWeb, context));
          });
    }
  }

  static Widget attachALinkWidget(
      context, bookingId, bookingStatus, isWeb, screenContext) {
    BookingDetailController bookingDetailController = Get.find();
    if (isWeb) {
      return Form(
          key: bookingDetailController.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                  padding: EdgeInsets.only(bottom: 5),
                  child: Text('Attach a link',
                      style: WebStyles.h6Bold(
                          color: ColorConsts.kHeadingsAndLogosColor))),
              Text("Attach a link to photos here",
                  style: WebStyles.h9(ColorConsts.kBodyTextColor,
                      letterspacing: 0.5)),
              const SizedBox(
                height: 15,
              ),
              inputField(
                context: context,
                isWeb: true,
                title: 'Add a link here',
                controller: bookingDetailController.linkController.value,
                inputType: TextInputType.text,
                obscureText: false,
                maxLines: 1,
                validator: Validators.attachALinkValidation,
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                      child: SettingButtons.cancelBtnCommon(
                          isWeb: true,
                          text: AppString.accountSettingCancelButton,
                          onPressed: () {
                            bookingDetailController.linkController.value.text =
                                bookingDetailController
                                    .folderName!.externalLink!;
                            Navigator.of(context, rootNavigator: true).pop();
                          })),
                  SizedBox(width: 30),
                  Expanded(
                    child: SettingButtons.submitBtnCommon(
                        isWeb: true,
                        text: AppString.accountSettingSubmitButton,
                        onPressed: () async {
                          if (bookingDetailController.formKey.currentState!
                              .validate()) {
                            EasyLoading.show(status: 'Adding link');
                            try {
                              int status = await Bookings().attachALink(
                                  bookingId,
                                  bookingDetailController
                                      .linkController.value.text);
                              EasyLoading.dismiss();
                              if (status == 200) {
                                bookingDetailController
                                    .getDeliverables(bookingId);

                                if (bookingStatus == "Confirmed") {
                                  showSnackBar(SuccessMessage.linkAttached,
                                      true, context);
                                } else {
                                  showSnackBar(SuccessMessage.linkUpdated, true,
                                      context);
                                }

                                Future.delayed(const Duration(seconds: 1), () {
                                  Navigator.of(context, rootNavigator: true)
                                      .pop();
                                });
                              } else {
                                Navigator.of(context, rootNavigator: true)
                                    .pop();
                                showSnackBar(
                                    SystemErrorMessages.failedAttachLink,
                                    false,
                                    context);
                              }
                            } catch (e) {
                              EasyLoading.dismiss();
                              String errorMessage = parseError(e);
                              showSnackBar(errorMessage, true, context);
                              debugPrint(
                                  "Error in createPackage: $errorMessage");
                            } finally {
                              EasyLoading.dismiss();
                            }
                          }
                        }),
                  ),
                ],
              ),
              SizedBox(
                height: isWeb ? 0 : 40,
              ),
            ],
          ));
    } else {
      return Form(
          key: bookingDetailController.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                  padding: EdgeInsets.only(top: 20, bottom: 5),
                  child: Text('Attach a link',
                      style: AppStyles.bodyBold(
                          color: ColorConsts.kHeadingsAndLogosColor))),
              Text("Attach a link to photos here",
                  style: AppStyles.h10(color: ColorConsts.kBodyTextColor)),
              const SizedBox(
                height: 15,
              ),
              inputField(
                context: context,
                isWeb: false,
                title: 'Add a link here',
                controller: bookingDetailController.linkController.value,
                inputType: TextInputType.text,
                obscureText: false,
                maxLines: 1,
                validator: Validators.attachALinkValidation,
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: SettingButtons.cancelBtnCommon(
                        isWeb: false,
                        text: AppString.accountSettingCancelButton,
                        onPressed: () {
                          Navigator.of(
                            context,
                          ).pop();
                        }),
                  ),
                  SizedBox(
                    width: 20,
                  ),
                  Expanded(
                    child: SettingButtons.submitBtnCommon(
                        isWeb: false,
                        text: AppString.accountSettingSubmitButton,
                        onPressed: () async {
                          if (bookingDetailController.formKey.currentState!
                              .validate()) {
                            EasyLoading.show(status: 'Adding link');
                            try {
                              int status = await Bookings().attachALink(
                                  bookingId,
                                  bookingDetailController
                                      .linkController.value.text);
                              EasyLoading.dismiss();
                              if (status == 200) {
                                bookingDetailController
                                    .getDeliverables(bookingId);
                                Navigator.of(
                                  context,
                                ).pop();

                                Future.delayed(const Duration(seconds: 1), () {
                                  if (bookingStatus == "Confirmed") {
                                    showSnackBar(SuccessMessage.linkAttached,
                                        true, context);
                                  } else {
                                    showSnackBar(SuccessMessage.linkUpdated,
                                        true, context);
                                  }
                                });
                              } else {
                                Navigator.of(
                                  context,
                                ).pop();
                                showSnackBar(
                                    SystemErrorMessages.failedAttachLink,
                                    false,
                                    context);
                              }
                            } catch (e) {
                              // Handle errors gracefully
                              EasyLoading.dismiss();
                              String errorMessage = parseError(e);
                              showSnackBar(errorMessage, true, context);
                              debugPrint(
                                  "Error in createPackage: $errorMessage");
                            } finally {
                              EasyLoading.dismiss();
                            }
                          }
                        }),
                  ),
                ],
              ),
              SizedBox(
                height: 40,
              ),
            ],
          ));
    }
  }
}
