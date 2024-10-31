import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/photoshoot_detail_action_text.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/becomeaph/become-photographer-web.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/action_widgets.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/create-booking/widgets/location-view-screen.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/screens/add-review-section.dart';
import 'package:nyoko/persistent-tab-view/persistent_bottom_nav_bar.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/widgets/buttons.dart';
import 'package:shimmer/shimmer.dart';

import '../../../settings/profile/widgets/inpurfeild.dart';

class BookingDetailWidgets {
  static Widget errorCard() {
    BookingDetailController bookingDetailController = Get.find();

    return bookingDetailController.error.value != ""
        ? Container(
            padding: const EdgeInsets.only(bottom: 10),
            child: InfoWidget(
              content: bookingDetailController.error.value,
              type: bookingDetailController.isError.value == true
                  ? AppString.error
                  : AppString.success,
            ),
          )
        : const SizedBox.shrink();
  }

  Widget topCard({context, bool? isWeb}) {
    BookingDetailController bookingDetailController = Get.find();

    return Container(
      padding: EdgeInsets.symmetric(vertical: isWeb! ? 0 : 15, horizontal: 15),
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
                  onTap: () {
                    if (isWeb!) {
                      HomeController().openPhotographerProfile(
                          context, bookingDetailController.userId!, true);
                    } else {
                      PersistentNavBarNavigator.pushNewScreen(context,
                          withNavBar: true,
                          screen: PhotographerProfile(
                            id: bookingDetailController.userId!,
                            fromChat: true,
                          ));
                    }
                  },
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: ColorConsts.kCardsColor,
                    child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: bookingDetailController.profilePicture!,
                        fit: BoxFit.cover,
                        width: MediaQuery.of(context).size.width * 0.048,
                        height: MediaQuery.of(context).size.width * 0.048,
                        placeholder: (context, url) => Center(
                          child: Shimmer.fromColors(
                            baseColor: Colors.grey,
                            highlightColor: Colors.white,
                            child: const Icon(
                              Icons.person,
                              color: Colors.black,
                              size: 30,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => const Icon(
                          Icons.error,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ),
                ),
          const SizedBox(width: 11),
          Flexible(
            fit: FlexFit.loose,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  maxLines: 3,
                  textHeightBehavior: const TextHeightBehavior(
                    applyHeightToFirstAscent: false,
                    applyHeightToLastDescent: false,
                  ),
                  text: TextSpan(
                      text: bookingDetailController.pacakgeName,
                      children: [
                        TextSpan(
                            text: ' photoshoot with ',
                            style: AppStyles.bodyLarge(lineHeight: 1.2)),
                        TextSpan(
                            text: bookingDetailController.name,
                            style: AppStyles.bodyLargeBold(),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                if (isWeb!) {
                                  HomeController().openPhotographerProfile(
                                      context,
                                      bookingDetailController.userId!,
                                      true);
                                } else {
                                  PersistentNavBarNavigator.pushNewScreen(
                                      context,
                                      withNavBar: true,
                                      screen: PhotographerProfile(
                                        id: bookingDetailController.userId!,
                                        fromChat: true,
                                      ));
                                }
                              }),
                      ],
                      style: AppStyles.bodyLargeBold()),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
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
          padding: const EdgeInsets.only(top: 22, bottom: 22),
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
              const SizedBox(width: 15),
              BookingDetailCommonWidgets.card(
                  text: bookingDetailController.time,
                  isWeb: isWeb,
                  icon: Icons.calendar_today_outlined,
                  width: width),
              const SizedBox(width: 15),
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

    return InkWell(
      onTap: () {
        if (isWeb) {
          showDialog(
              context: context,
              builder: (context) {
                return CustomDialog(
                    widget: MapViewWidget(
                      height: MediaQuery.of(context).size.height * 0.5,
                      width: MediaQuery.of(context).size.width * 0.4,
                      myLocation: LatLng(
                          double.parse(bookingDetailController
                              .selectedBooking!.value.lat!),
                          double.parse(bookingDetailController
                              .selectedBooking!.value.lng!)),
                    ),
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

    return Container(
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
                child:
                    BookingDetailCommonWidgets.smallHeading('BOOKING STATUS'),
              ),
              BookingDetailCommonWidgets.statusWidget(bookingDetailController
                  .selectedBooking!.value.bookingStatus!.name)
            ],
          ),
          Text(
              ProfileController().isVerifiedPhotographer
                  ? '${statusGuidesPhotographer.firstWhere((element) => element['status'] == bookingDetailController.selectedBooking!.value.bookingStatus?.name)['description']}'
                  : '${statusGuidesUser.firstWhere((element) => element['status'] == bookingDetailController.selectedBooking!.value.bookingStatus?.name)['description']}',
              style: AppStyles.smallBody(ColorConsts.kHeadingsAndLogosColor))
        ],
      ),
    );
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
          ? Text(title, style: AppStyles.bodySemiBold())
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
            horizontal: horizontalPadding, vertical: isWeb == true ? 20 : 15),
      ),
    );
  }

  static Widget actionsWidget({bool? isWeb, context}) {
    BookingDetailController bookingDetailController = Get.find();

    if (bookingDetailController.dispute == true) {
      return const SizedBox.shrink();
    } else {
      if (ProfileController().isVerifiedPhotographer == true) {
        return UserActionButtons().show(context, isWeb);
      } else {
        return UserActionButtons().show(context, isWeb);
      }
    }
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
          // enableDrag: true,
          // isDismissible: true,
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
          builder: (context) {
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
                    attachALinkWidget(context, bookingId, bookingStatus, isWeb),
                  ],
                ));
          });
    } else {
      return showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
              backgroundColor: ColorConsts.kCardsColor,
              content: StatefulBuilder(builder: (context, setState) {
                return SizedBox(
                  width: MediaQuery.of(context).size.width * 0.3,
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
                              itemBuilder: (context, index) {
                                return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 0,
                                      horizontal: 20,
                                    ),
                                    child: attachALinkWidget(context, bookingId,
                                        bookingStatus, isWeb));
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
  }

  static Widget attachALinkWidget(context, bookingId, bookingStatus, isWeb) {
    TextEditingController link = TextEditingController();
    PhotovaultController photovaultController = Get.find();

    link.text = photovaultController.link.value;
    final formKey = GlobalKey<FormState>();

    return Form(
        key: formKey,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
                padding: EdgeInsets.only(top: isWeb ? 0 : 20, bottom: 5),
                child: Text('Attach a link',
                    style: isWeb
                        ? WebStyles.h6Bold(
                            color: ColorConsts.kHeadingsAndLogosColor)
                        : AppStyles.bodyBold(
                            color: ColorConsts.kHeadingsAndLogosColor))),
            Text("Attach a link to photos here",
                style: isWeb == true
                    ? WebStyles.h9(ColorConsts.kBodyTextColor,
                        letterspacing: 0.5)
                    : AppStyles.h10(color: ColorConsts.kBodyTextColor)),
            const SizedBox(
              height: 15,
            ),
            inputField(
              isWeb: isWeb,
              title: 'Add a link here',
              controller: link,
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
                      isWeb: isWeb,
                      text: AppString.accountSettingCancelButton,
                      onPressed: () {
                        Navigator.of(context).pop();
                      }),
                ),
                SizedBox(
                  width: isWeb ? 30 : 20,
                ),
                Expanded(
                  child: SettingButtons.submitBtnCommon(
                      isWeb: isWeb,
                      text: AppString.accountSettingSubmitButton,
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          EasyLoading.show(status: 'Adding link');
                          int status = await Bookings()
                              .attachALink(bookingId, link.text);
                          EasyLoading.dismiss();
                          if (status == 200) {
                            photovaultController.link.value = link.text;
                            Navigator.of(context).pop();
                            if (bookingStatus == "Confirmed") {
                              showSnackBar(
                                  "Link successfully attached, now you can deliver the booking",
                                  true,
                                  context);
                            } else {
                              showSnackBar(
                                  "Link successfully updated", true, context);
                            }
                          } else {
                            if (isWeb) {
                              Navigator.of(context).pop();
                            }
                            showSnackBar(
                                "Failed to attach Link. Try again later",
                                false,
                                context);
                          }
                        }
                      }),
                ),
              ],
            ),
            SizedBox(
              height: isWeb ? 20 : 40,
            ),
          ],
        ));
  }
}
