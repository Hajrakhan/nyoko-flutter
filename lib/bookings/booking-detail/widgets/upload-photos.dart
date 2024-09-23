import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/bookings/photovault/upload.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:shimmer/shimmer.dart';

Widget uploadPhotosButton(bookingStatus, bookingId, context) {
  final formKey = GlobalKey<FormState>();
  PhotovaultController photovaultController = Get.find();
  TextEditingController link = TextEditingController();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.start,
    children: [
      Text(
        'You can either attach an external link or upload photos directly through Nyoko.',
        style: AppStyles.smallBody(ColorConsts.kBodyTextColor),
      ),
      const SizedBox(
        height: 20,
      ),
      Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () async {
                link.text = photovaultController.link.value;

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
                        child: Form(
                            key: formKey,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Center(
                                  child: Container(
                                    alignment: Alignment.center,
                                    padding: EdgeInsets.only(top: 7),
                                    width: 40,
                                    child: const Divider(
                                        thickness: 5, color: ColorConsts.other),
                                  ),
                                ),
                                Container(
                                    padding: const EdgeInsets.only(
                                        top: 20, bottom: 5),
                                    child: const Text(
                                      'Attach a link',
                                      style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: kFontFamily),
                                    )),
                                const Text(
                                  "Attach a link to photos here",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: ColorConsts.kBodyTextColor,
                                    fontFamily: kFontFamily,
                                  ),
                                ),
                                const SizedBox(
                                  height: 15,
                                ),
                                inputField(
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
                                  children: [
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                      },
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                          horizontal: 52,
                                        ),
                                        backgroundColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                              AlignmentConstants.borderRadius),
                                          side: const BorderSide(
                                              color:
                                                  ColorConsts.kBodyTextColor),
                                        ),
                                      ),
                                      child: Text("Cancel",
                                          style: AppStyles.bodySemiBold(
                                              color:
                                                  ColorConsts.kBodyTextColor)),
                                    ),
                                    const SizedBox(
                                      width: 10,
                                    ),
                                    Expanded(
                                      child: TextButton(
                                        onPressed: () async {
                                          if (formKey.currentState!
                                              .validate()) {
                                            EasyLoading.show(
                                                status: 'Adding link');
                                            int status = await Bookings()
                                                .attachALink(
                                                    bookingId, link.text);
                                            EasyLoading.dismiss();
                                            if (status == 200) {
                                              photovaultController.link.value =
                                                  link.text;
                                              Navigator.of(context).pop();
                                              if (bookingStatus ==
                                                  "Confirmed") {
                                                showSnackBar(
                                                    "Link successfully attached, now you can deliver the booking",
                                                    true,
                                                    context);
                                              } else {
                                                showSnackBar(
                                                    "Link successfully updated",
                                                    true,
                                                    context);
                                              }
                                            } else {
                                              showSnackBar(
                                                  "Failed to attach Link. Try again later",
                                                  false,
                                                  context);
                                            }
                                          }
                                        },
                                        style: ButtonStyle(
                                          backgroundColor:
                                              MaterialStateProperty.all(
                                                  ColorConsts
                                                      .kHeadingsAndLogosColor),
                                          shape: MaterialStateProperty.all<
                                              RoundedRectangleBorder>(
                                            RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(7),
                                            ),
                                          ),
                                          padding: MaterialStateProperty.all(
                                            const EdgeInsets.symmetric(
                                                vertical: 10, horizontal: 25),
                                          ),
                                        ),
                                        child: const Text(
                                          'Submit',
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(
                                  height: 40,
                                ),
                              ],
                            )),
                      );
                    });
              },
              child: Container(
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(AlignmentConstants.borderRadius),
                    border: Border.all(
                        color: ColorConsts.kAuthButtonColor, width: 0.9)),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.visibility,
                        color: ColorConsts.kAuthButtonColor, size: 15),
                    SizedBox(
                      width: 10,
                    ),
                    Text('Attach Link',
                        style: TextStyle(
                          fontFamily: kFontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        )),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: photovaultController.isLoading.value == true
                ? uploadButtonShimmer(context)
                : GestureDetector(
                    onTap: () {
                      PersistentNavBarNavigator.pushNewScreen(context,
                          screen: UploadManagerScreen(
                            bookingStatus: bookingStatus,
                            bookingId: int.parse(photovaultController
                                .folderName!.folder!
                                .split('/')[1]),
                            folderName:
                                photovaultController.folderName!.folder ?? '',
                          ));
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      // margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                              AlignmentConstants.borderRadius),
                          border: Border.all(
                              color: ColorConsts.kHighlightColor, width: 0.9)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            'assets/icons/upload.svg',
                            height: 20,
                            fit: BoxFit.fitWidth,
                            allowDrawingOutsideViewBox: true,
                            colorFilter: const ColorFilter.mode(
                                ColorConsts.kHighlightColor, BlendMode.srcATop),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Text(
                              bookingStatus != 'Confirmed'
                                  ? 'Edit Photos'
                                  : 'Upload Photos',
                              style: const TextStyle(
                                fontFamily: kFontFamily,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              )),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    ],
  );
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
