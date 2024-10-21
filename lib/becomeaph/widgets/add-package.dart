import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/image_picker.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/becomeaph/become-photo-controller.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/widgets/attach-potfolio.dart';
import 'package:nyoko/packages/widgets/reused-widgets.dart';
import 'package:nyoko/persistent-tab-view/persistent_bottom_nav_bar.dart';
import 'package:nyoko/settings/account_settings/account-web.dart';
import 'package:nyoko/settings/account_settings/screens/change_currency.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:shimmer/shimmer.dart';

class AddPackage {
  view(context, Function onPressed, bool isWeb) {
    BecomePhotographerController controller = Get.find();

    return GestureDetector(
        onTap: (() => FocusScope.of(context).unfocus()),
        child: Obx(() => Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: isWeb == true
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                ReusedWidgets.headingWidget('Add a Package'),
                const SizedBox(height: 10),
                Text(
                  'Elevate your presence by adding a package to showcase your profile.',
                  textAlign: isWeb ? TextAlign.center : TextAlign.start,
                  style: const TextStyle(
                    color: ColorConsts.kBodyTextColor,
                    fontSize: 14,
                    fontFamily: kFontFamily,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Form(
                  key: controller.packagesController.formKey,
                  child: Container(
                    padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        controller.packagesController.error.value != ""
                            ? Container(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: InfoWidget(
                                  content:
                                      controller.packagesController.error.value,
                                  type: controller.packagesController.isError
                                              .value ==
                                          true
                                      ? AppString.error
                                      : AppString.success,
                                ),
                              )
                            : const SizedBox.shrink(),
                        const SizedBox(height: 20),
                        controller.packagesController.selectedImagePath.value ==
                                ""
                            ? PackagesWidgets.pkgCoverButton(
                                context,
                                () async {
                                  bool? temp = kIsWeb
                                      ? true
                                      : await checkForPermissions(context);
                                  if (temp == true) {
                                    await pickImage(
                                      maxWidth: 1920,
                                      maxHeight: 1080,
                                      imageQuality: 80,
                                    ).then((value) async {
                                      controller.packagesController.file =
                                          value;
                                      controller
                                          .packagesController
                                          .selectedImagePath
                                          .value = value!.path;
                                    });
                                  }
                                },
                              )
                            : GestureDetector(
                                onTap: () async {
                                  bool? temp = kIsWeb
                                      ? true
                                      : await checkForPermissions(context);
                                  if (temp == true) {
                                    await pickImage(
                                      maxWidth: 1920,
                                      maxHeight: 1080,
                                      imageQuality: 80,
                                    ).then((value) {
                                      controller.packagesController.file =
                                          value;
                                      controller
                                          .packagesController
                                          .selectedImagePath
                                          .value = value!.path;
                                    });
                                  }
                                },
                                child: Stack(children: [
                                  //math the _selectedImagePath with urlRegEx
                                  controller.urlRegex.hasMatch(controller
                                          .packagesController
                                          .selectedImagePath
                                          .value)
                                      ? kIsWeb
                                          ? Container(
                                              height: 250,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Image.network(
                                                controller.packagesController
                                                    .selectedImagePath.value,
                                                fit: BoxFit.fitWidth,
                                              ),
                                            )
                                          : Container(
                                              height: AlignmentConstants
                                                  .packageImageHeight,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        AlignmentConstants
                                                            .borderRadius),
                                                image: DecorationImage(
                                                  image: NetworkImage(
                                                    controller
                                                        .packagesController
                                                        .selectedImagePath
                                                        .value,
                                                  ),
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            )
                                      : kIsWeb
                                          ? Container(
                                              height: 250,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Image.network(
                                                controller.packagesController
                                                    .selectedImagePath.value,
                                                fit: BoxFit.fitWidth,
                                              ),
                                            )
                                          : Container(
                                              height: 200,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        AlignmentConstants
                                                            .borderRadius),
                                                image: DecorationImage(
                                                  image: FileImage(
                                                    File(controller
                                                        .packagesController
                                                        .selectedImagePath
                                                        .value),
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
                                        controller.packagesController
                                            .selectedImagePath.value = ""
                                      },
                                      child: Container(
                                        height: 30,
                                        width: 30,
                                        decoration: BoxDecoration(
                                          color: ColorConsts.kCardsColor
                                              .withOpacity(0.7),
                                          borderRadius: BorderRadius.circular(
                                              AlignmentConstants.borderRadius),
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
                                attachPortfolio(context, isWeb);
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
                                      padding: const EdgeInsets.only(right: 20),
                                      child: controller.packagesController
                                              .portfolioIds.value.isNotEmpty
                                          ? const Icon(
                                              Icons.done,
                                              color: ColorConsts
                                                  .kAcceptButtonColor,
                                            )
                                          : const Icon(
                                              Icons.link,
                                              color: ColorConsts.kBodyTextColor,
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
                                child: controller.packagesController.catagories
                                        .isNotEmpty
                                    ? DropdownButtonFormField(
                                        isExpanded: true,
                                        dropdownColor: ColorConsts.kCardsColor,
                                        value: controller.packagesController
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
                                            borderRadius: BorderRadius.circular(
                                                AlignmentConstants
                                                    .borderRadius),
                                            borderSide: const BorderSide(
                                              color:
                                                  ColorConsts.kInputFieldColor,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderSide: const BorderSide(
                                                color: ColorConsts.kCardsColor,
                                                width: 2),
                                            borderRadius: BorderRadius.circular(
                                                AlignmentConstants
                                                    .borderRadius),
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 10, horizontal: 20),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                                AlignmentConstants
                                                    .borderRadius),
                                          ),
                                          filled: true,
                                          fillColor: ColorConsts.kCardsColor,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                        iconSize: 30,
                                        iconEnabledColor:
                                            ColorConsts.kBodyTextColor,
                                        items: controller
                                            .packagesController.catagories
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
                                          controller.packagesController
                                              .selectedCategory = (value!).obs;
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
                                              Radius.circular(AlignmentConstants
                                                  .borderRadius),
                                            ),
                                          ),
                                        ),
                                      ))),
                        const SizedBox(height: 20),
                        inputField(
                            title: 'Title',
                            controller: controller
                                .packagesController.titleController.value,
                            maxLength: 100,
                            inputType: TextInputType.text,
                            obscureText: false,
                            validator: Validators.titleValidation,
                            required: true),
                        const SizedBox(height: 12),

                        inputField(
                            title: 'Package Description',
                            controller: controller
                                .packagesController.descriptionController.value,
                            inputType: TextInputType.text,
                            obscureText: false,
                            maxLines: 8,
                            minLines: 4,
                            required: true,
                            validator: Validators.descriptionValidation),
                        //price Feild with trailing icon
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

                                  GoRouter.of(context)
                                      .push('/${AppRoutes.accountScreenWeb}');
                                  PackagesController packagesController =
                                      Get.find();
                                  packagesController.profileController
                                      .getMyCurrency();

                                  packagesController.getPackages();
                                },
                                child: Text(
                                  controller.packagesController
                                      .profileController.selectedCurrency.value,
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
                          controller: controller
                              .packagesController.priceController.value,
                          inputType: TextInputType.number,
                          obscureText: false,
                          context: context,
                          validator: Validators.priceValidation,
                        ),

                        const SizedBox(height: 20),
                        //A feild to search for a location
                        //hide the feild is locationids is not empty
                        controller.packagesController.locationIds.value == -1
                            ? Padding(
                                padding: const EdgeInsets.only(bottom: 20),
                                child: inputField(
                                    title: 'Search Location',
                                    required: true,
                                    inputType: TextInputType.text,
                                    obscureText: false,
                                    enabled: controller.packagesController
                                                .locationLoading.value ==
                                            true
                                        ? false
                                        : true,
                                    onChanged: (value) async {
                                      controller.packagesController.predictions
                                              .value =
                                          await controller.places
                                              .findAutocompletePredictions(
                                        value,
                                      );
                                    },
                                    validator: Validators.locationValidation),
                              )
                            : const SizedBox(),

                        controller.packagesController.predictions.value
                                    .predictions.isNotEmpty &&
                                controller
                                        .packagesController.locationIds.value ==
                                    -1
                            ? ListView.builder(
                                shrinkWrap: true,
                                itemCount: controller.packagesController
                                    .predictions.value.predictions.length,
                                itemBuilder: (context, index) {
                                  return ListTile(
                                      title: Text(
                                          controller
                                              .packagesController
                                              .predictions
                                              .value
                                              .predictions[index]
                                              .fullText,
                                          style: const TextStyle(
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            fontFamily: kFontFamily,
                                          )),
                                      onTap: () => {
                                            if (controller.packagesController
                                                .packages.isNotEmpty)
                                              {
                                                controller.packagesController
                                                    .onLocationUpdated(
                                                        controller
                                                            .packagesController
                                                            .predictions
                                                            .value
                                                            .predictions[index],
                                                        0)
                                              }
                                            else
                                              {
                                                controller.packagesController
                                                    .onLocationSelected(
                                                        context, index)
                                              }
                                          });
                                },
                              )
                            : const SizedBox(),
                        //show locations selected in chips

                        controller.packagesController.locationIds.value == -1
                            ? SizedBox()
                            : Chip(
                                backgroundColor: ColorConsts.kBackgroundColor,
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                      color:
                                          ColorConsts.kHeadingsAndLogosColor),
                                  borderRadius: BorderRadius.circular(
                                      AlignmentConstants.borderRadius),
                                ),
                                label: Text(
                                  '${controller.packagesController.location.value.address}',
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
                                  controller.packagesController.deleteLocation(
                                      controller
                                          .packagesController.location.value);
                                },
                              ),

                        const SizedBox(height: 20),
                        buttonCustom(
                            context: context,
                            title: 'Submit',
                            onPressed: () => onPressed()),
                        const SizedBox(
                          height: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )));
  }
}
