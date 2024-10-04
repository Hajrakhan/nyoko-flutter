import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/functions/image_picker.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/packages/widgets/attach-potfolio.dart';
import 'package:nyoko/packages/widgets/reused-widgets.dart';
import 'package:nyoko/settings/account_settings/screens/change_currency.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/persistent-tab-view/persistent_bottom_nav_bar.dart';

import 'package:shimmer/shimmer.dart';

class CreatePkgWidget extends StatelessWidget {
  CreatePkgWidget({super.key});

  //user currency code
  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);

  @override
  Widget build(BuildContext context) {
    PackagesController packagesController = Get.put(PackagesController());

    return Scaffold(
        appBar: AppBar(),
        body: Obx(
          () => Form(
            key: packagesController.formKey,
            child: SingleChildScrollView(
                child: SingleChildScrollView(
              child: Container(
                padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom),
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          packagesController.error.value != ""
                              ? Container(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: InfoWidget(
                                    content: packagesController.error.value,
                                    type:
                                        packagesController.isError.value == true
                                            ? AppString.error
                                            : AppString.success,
                                  ),
                                )
                              : const SizedBox.shrink(),
                          const SizedBox(height: 20),

                          packagesController.selectedImagePath.value == ""
                              ? PackagesWidgets.pkgCoverButton(
                                  context,
                                  () async {
                                    bool? temp =
                                        await checkForPermissions(context);
                                    if (temp == true) {
                                      pickImage(
                                        source: ImageSource.gallery,
                                        maxWidth: 1920,
                                        maxHeight: 1080,
                                        imageQuality: 80,
                                      ).then((value) {
                                        packagesController.selectedImagePath
                                            .value = value!.path;
                                      });
                                    }
                                  },
                                )
                              : GestureDetector(
                                  onTap: () async {
                                    bool? temp =
                                        await checkForPermissions(context);
                                    if (temp == true) {
                                      pickImage(
                                        source: ImageSource.gallery,
                                        maxWidth: 1920,
                                        maxHeight: 1080,
                                        imageQuality: 80,
                                      ).then((value) {
                                        packagesController.selectedImagePath
                                            .value = value!.path;
                                      });
                                    }
                                  },
                                  child: Stack(children: [
                                    Container(
                                      height:
                                          AlignmentConstants.packageImageHeight,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                            AlignmentConstants.borderRadius),
                                        image: DecorationImage(
                                          image: FileImage(
                                            File(packagesController
                                                .selectedImagePath.value),
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 10,
                                      right: 10,
                                      child: GestureDetector(
                                        onTap: () => {
                                          packagesController
                                              .selectedImagePath.value = ""
                                        },
                                        child: Container(
                                          height: 30,
                                          width: 30,
                                          decoration: BoxDecoration(
                                            color: ColorConsts.kCardsColor
                                                .withOpacity(0.7),
                                            borderRadius: BorderRadius.circular(
                                                AlignmentConstants
                                                    .borderRadius),
                                          ),
                                          child: const Icon(Icons.delete,
                                              color: Colors.red),
                                        ),
                                      ),
                                    ),
                                  ]),
                                ),
                          const SizedBox(height: 20),

                          Container(
                              width: double.infinity,
                              height: 50,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: ColorConsts.kCardsColor,
                                borderRadius: BorderRadius.circular(
                                    AlignmentConstants.borderRadius),
                              ),
                              child: InkWell(
                                onTap: () {
                                  attachPortfolio(context);
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(left: 20),
                                      child: Text(
                                        "Attach Portfolio Images",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: ColorConsts.kBodyTextColor,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                        padding:
                                            const EdgeInsets.only(right: 20),
                                        child: packagesController
                                                .portfolioIds.value.isNotEmpty
                                            ? const Icon(
                                                Icons.done,
                                                color: ColorConsts
                                                    .kAcceptButtonColor,
                                              )
                                            : const Icon(
                                                Icons.link,
                                                color:
                                                    ColorConsts.kBodyTextColor,
                                              ))
                                  ],
                                ),
                              )),
                          const SizedBox(height: 20),
                          Container(
                              width: double.infinity,
                              height: 50,
                              decoration: BoxDecoration(
                                color: ColorConsts.kCardsColor,
                                borderRadius: BorderRadius.circular(
                                    AlignmentConstants.borderRadius),
                              ),
                              child: Center(
                                  child: packagesController
                                          .catagories.isNotEmpty
                                      ? DropdownButtonFormField(
                                          isExpanded: true,
                                          dropdownColor:
                                              ColorConsts.kCardsColor,
                                          value: packagesController
                                              .selectedCategory?.value,
                                          menuMaxHeight: 300,
                                          alignment: Alignment.centerLeft,
                                          decoration: InputDecoration(
                                            label: const Row(
                                              children: [
                                                Text(
                                                  "Category",
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w400,
                                                    color: ColorConsts
                                                        .kBodyTextColor,
                                                  ),
                                                ),
                                                Text(
                                                  ' *',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.red,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      AlignmentConstants
                                                          .borderRadius),
                                              borderSide: const BorderSide(
                                                color: ColorConsts
                                                    .kInputFieldColor,
                                              ),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                  color:
                                                      ColorConsts.kCardsColor,
                                                  width: 2),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      AlignmentConstants
                                                          .borderRadius),
                                            ),
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    vertical: 10,
                                                    horizontal: 20),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      AlignmentConstants
                                                          .borderRadius),
                                            ),
                                            filled: true,
                                            fillColor: ColorConsts.kCardsColor,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          iconSize: 30,
                                          iconEnabledColor:
                                              ColorConsts.kBodyTextColor,
                                          items: packagesController.catagories
                                              .map((e) => DropdownMenuItem<
                                                      BookingCatagory>(
                                                    value: e,
                                                    child: Text(
                                                      e.name,
                                                      style: const TextStyle(
                                                        fontSize: 15,
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ))
                                              .toList(),
                                          onChanged: (value) {
                                            packagesController
                                                    .selectedCategory =
                                                (value!).obs;
                                          },
                                        )
                                      : Shimmer.fromColors(
                                          baseColor: Colors.black26,
                                          highlightColor: Colors.grey[300]!,
                                          child: Container(
                                            width: double.infinity,
                                            height: 60,
                                            decoration: const BoxDecoration(
                                              color: ColorConsts.kCardsColor,
                                              borderRadius: BorderRadius.all(
                                                Radius.circular(
                                                    AlignmentConstants
                                                        .borderRadius),
                                              ),
                                            ),
                                          ),
                                        ))),
                          const SizedBox(height: 20),
                          inputField(
                              title: 'Title',
                              required: true,
                              controller:
                                  packagesController.titleController.value,
                              maxLength: 100,
                              inputType: TextInputType.text,
                              obscureText: false,
                              validator: Validators.titleValidation),

                          const SizedBox(height: 12),
                          inputField(
                              title: 'Package Description',
                              required: true,
                              controller: packagesController
                                  .descriptionController.value,
                              inputType: TextInputType.text,
                              obscureText: false,
                              maxLines: 8,
                              minLines: 4,
                              validator: Validators.descriptionValidation),
                          const SizedBox(height: 12),

                          inputField(
                            title: 'Price Per Hour',
                            required: true,
                            trailingIcon: GestureDetector(
                              onTap: () {},
                              child: Container(
                                width: 60,
                                height: 60,
                                decoration: const BoxDecoration(
                                  color: ColorConsts.other,
                                  borderRadius: BorderRadius.only(
                                    bottomRight: Radius.circular(
                                        AlignmentConstants.borderRadius),
                                    topRight: Radius.circular(
                                        AlignmentConstants.borderRadius),
                                  ),
                                ),
                                child: Center(
                                    child: InkWell(
                                  onTap: () async {
                                    Get.delete<ProfileController>();
                                    await PersistentNavBarNavigator
                                        .pushNewScreen(context,
                                            screen: ChangeCurrency());
                                    PackagesController packagesController =
                                        Get.find();
                                    packagesController.profileController
                                        .getMyCurrency();

                                    packagesController.getPackages();
                                  },
                                  child: Text(
                                    packagesController.profileController
                                        .selectedCurrency.value,
                                    style:
                                        AppStyles.mediumSemiBoldBody().copyWith(
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )),
                              ),
                            ),
                            controller:
                                packagesController.priceController.value,
                            inputType: TextInputType.number,
                            obscureText: false,
                            context: context,
                            validator: Validators.priceValidation,
                          ),

                          const SizedBox(height: 15),
                          //A feild to search for a location
                          //hide the feild is locationids is not empty
                          packagesController.locationIds.value == -1
                              ? Padding(
                                  padding: const EdgeInsets.only(bottom: 20),
                                  child: inputField(
                                      title: 'Search Location',
                                      required: true,
                                      controller: packagesController
                                          .locationController.value,
                                      inputType: TextInputType.text,
                                      obscureText: false,
                                      enabled: packagesController
                                                  .locationLoading.value ==
                                              true
                                          ? false
                                          : true,
                                      onChanged: (value) async {
                                        packagesController.predictions.value =
                                            await places
                                                .findAutocompletePredictions(
                                          value,
                                        );
                                      },
                                      validator: Validators.locationValidation),
                                )
                              : const SizedBox(),

                          packagesController.predictions.value.predictions
                                      .isNotEmpty &&
                                  packagesController.locationIds.value == -1
                              ? ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: packagesController
                                      .predictions.value.predictions.length,
                                  itemBuilder: (context, index) {
                                    return ListTile(
                                        title: Text(
                                            packagesController.predictions.value
                                                .predictions[index].fullText,
                                            style: const TextStyle(
                                              color: ColorConsts
                                                  .kHeadingsAndLogosColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              fontFamily: kFontFamily,
                                            )),
                                        onTap: () => packagesController
                                            .onLocationSelected(
                                                context, index));
                                  },
                                )
                              : const SizedBox(),
                          //show locations selected in chips
                          if (packagesController.locationIds.value != -1)
                            Chip(
                              backgroundColor: ColorConsts.kBackgroundColor,
                              shape: RoundedRectangleBorder(
                                side: const BorderSide(
                                    color: ColorConsts.kHeadingsAndLogosColor),
                                borderRadius: BorderRadius.circular(
                                    AlignmentConstants.borderRadius),
                              ),
                              label: Text(
                                '${packagesController.location.value.address}',
                                style: const TextStyle(
                                    color: ColorConsts.kHeadingsAndLogosColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600),
                              ),
                              deleteIcon: const Icon(
                                Icons.cancel_outlined,
                                size: 16,
                                color: ColorConsts.kHeadingsAndLogosColor,
                              ),
                              onDeleted: () {
                                packagesController.deleteLocation(
                                    packagesController.location.value);
                              },
                            ),

                          const SizedBox(height: 30),
                          //button to  submit the form
                          buttonCustom(
                              context: context,
                              title: 'Submit',
                              onPressed: () =>
                                  packagesController.createPackage(context))
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: AlignmentConstants.bottomPadding,
                    )
                  ],
                ),
              ),
            )),
          ),
        ));
  }
}
