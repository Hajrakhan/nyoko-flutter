import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/image_picker.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/packages/widgets/attach-potfolio.dart';
import 'package:nyoko/settings/account_settings/screens/change_currency.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/packages/widgets/reused-widgets.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/persistent-tab-view/persistent_bottom_nav_bar.dart';

import 'package:shimmer/shimmer.dart';

class EditPkgWidget extends StatelessWidget {
  final PackageModel? pkg;
  final int index;
  EditPkgWidget({super.key, this.pkg, required this.index});
  final RegExp urlRegex = RegExp(r'^(?:[a-z]+:)?//', caseSensitive: false);
  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);

  @override
  Widget build(BuildContext context) {
    PackagesController packagesController = Get.find();
    ProfileController profileController = Get.put(ProfileController());
    profileController.getMyCurrency();
    print(packagesController.titleController.value.text);
    return Form(
      key: packagesController.formKey,
      child: Scaffold(
        appBar: AppBar(
            leading: backButton(context, onPressed: () {
          Navigator.of(context).pop();
          Navigator.of(context).pop();
        })),
        body: SingleChildScrollView(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: 0,
                  minWidth: double.infinity,
                ),
                child: Obx(
                  () => Column(
                    children: [
                      packagesController.error.value != ""
                          ? Container(
                              padding: const EdgeInsets.only(
                                  left: 20, right: 20, bottom: 10),
                              child: InfoWidget(
                                content: packagesController.error.value,
                                type: packagesController.isError.value == true
                                    ? AppString.error
                                    : AppString.success,
                              ),
                            )
                          : const SizedBox.shrink(),
                      Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: AlignmentConstants.horizontalPadding),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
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
                                      //math the _selectedImagePath with urlRegEx
                                      urlRegex.hasMatch(packagesController
                                              .selectedImagePath.value)
                                          ? Container(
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
                                                    packagesController
                                                        .selectedImagePath
                                                        .value,
                                                  ),
                                                  fit: BoxFit.cover,
                                                ),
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
                                                    File(packagesController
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
                                            packagesController
                                                .selectedImagePath.value = ""
                                          },
                                          child: Container(
                                            height: 30,
                                            width: 30,
                                            decoration: BoxDecoration(
                                              color: ColorConsts.kCardsColor
                                                  .withOpacity(0.7),
                                              borderRadius:
                                                  BorderRadius.circular(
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
                            //drop down feild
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
                                                  color: ColorConsts
                                                      .kBodyTextColor,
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
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      color: ColorConsts
                                                          .kBodyTextColor,
                                                    ),
                                                  ),
                                                  Text(
                                                    ' *',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.bold,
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
                                              fillColor:
                                                  ColorConsts.kCardsColor,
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
                                inputType: TextInputType.text,
                                obscureText: false,
                                validator: Validators.titleValidation),
                            const SizedBox(height: 20),
                            //price Feild with trailing icon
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

                                      packagesController.profileController
                                          .getMyCurrency();

                                      packagesController.getPackages();
                                    },
                                    child: Text(
                                      packagesController.profileController
                                          .selectedCurrency.value,
                                      style: AppStyles.mediumSemiBoldBody()
                                          .copyWith(
                                        color:
                                            ColorConsts.kHeadingsAndLogosColor,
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

                            const SizedBox(height: 20),
                            inputField(
                                title: 'Package Description',
                                controller: packagesController
                                    .descriptionController.value,
                                inputType: TextInputType.text,
                                obscureText: false,
                                maxLines: 8,
                                minLines: 4,
                                required: true,
                                validator: Validators.descriptionValidation),
                            const SizedBox(height: 10),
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
                                              packagesController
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
                                          onTap: () => packagesController
                                              .onLocationSelected(
                                                  context, index));
                                    },
                                  )
                                : const SizedBox(),
                            const SizedBox(height: 20),

                            buttonCustom(
                                context: context,
                                title: 'Submit',
                                onPressed: () => packagesController
                                    .updatePackage(context, index)),
                            const SizedBox(
                              height: AlignmentConstants.bottomPadding,
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
          ),
        ),
      ),
    );
  }
}
