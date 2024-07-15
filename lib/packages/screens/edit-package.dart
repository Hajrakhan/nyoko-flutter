import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/packages/widgets/priceFeild.dart';
import 'package:nyoko/settings/account_settings/screens/change_currency.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:nyoko/settings/widgets/reused-widgets.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/packages/widgets/cover.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:shimmer/shimmer.dart';

class EditPkgWidget extends StatelessWidget {
  final PackageModel? pkg;
  final int index;
  EditPkgWidget({super.key, this.pkg, required this.index});
  final RegExp urlRegex = RegExp(r'^(?:[a-z]+:)?//', caseSensitive: false);

  @override
  Widget build(BuildContext context) {
    PackagesController packagesController = Get.find();
    ProfileController profileController = Get.put(ProfileController());
    packagesController.initializeEditPackage(index);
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
                              padding: const EdgeInsets.only(bottom: 10),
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
                                ? pkgCoverButton(
                                    context,
                                    () async {
                                      bool? temp =
                                          await checkForPermissions(context);
                                      if (temp == true) {
                                        ImagePicker()
                                            .pickImage(
                                                source: ImageSource.gallery,
                                                requestFullMetadata: false)
                                            .then((value) {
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
                                        ImagePicker()
                                            .pickImage(
                                                source: ImageSource.gallery,
                                                requestFullMetadata: false)
                                            .then((value) {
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
                                decoration: BoxDecoration(
                                  color: ColorConsts.kCardsColor,
                                  borderRadius: BorderRadius.circular(
                                      AlignmentConstants.borderRadius),
                                ),
                                child: Center(
                                    child: packagesController
                                            .catagories.isNotEmpty
                                        ? Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.only(
                                                right: AlignmentConstants
                                                        .paddingInsideCards -
                                                    5,
                                                left: AlignmentConstants
                                                    .paddingInsideCards),
                                            child: DropdownButtonFormField(
                                              isExpanded: true,
                                              dropdownColor:
                                                  ColorConsts.kCardsColor,
                                              value: packagesController
                                                  .selectedCategory?.value,
                                              menuMaxHeight: 300,
                                              alignment: Alignment.centerLeft,
                                              decoration: const InputDecoration(
                                                border: InputBorder.none,
                                              ),
                                              iconSize: 30,
                                              iconEnabledColor:
                                                  ColorConsts.kBodyTextColor,
                                              hint: const Text(
                                                'Select Category',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              items: packagesController
                                                  .catagories
                                                  .map((e) => DropdownMenuItem<
                                                          BookingCatagory>(
                                                        value: e,
                                                        child: Text(
                                                          '${e.name} ',
                                                          style:
                                                              const TextStyle(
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
                                            ),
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
                            SettingsReusedWidgets.inputFeildCommon(
                                hintText: 'Title',
                                controller:
                                    packagesController.titleController.value,
                                inputType: TextInputType.text,
                                obscureText: false,
                                validator: Validators.titleValidation),
                            const SizedBox(height: 20),
                            //price Feild with trailing icon

                            priceFeildPkg(
                                hintText: 'Price Per Hour',
                                controller:
                                    packagesController.priceController.value,
                                inputType: TextInputType.number,
                                obscureText: false,
                                context: context,
                                validator: Validators.priceValidation,
                                currency:
                                    profileController.selectedCurrency.value,
                                onTap: () async {
                                  Get.delete<ProfileController>();
                                  await PersistentNavBarNavigator.pushNewScreen(
                                      context,
                                      screen: ChangeCurrency());
                                  PackagesController packagesController =
                                      Get.find();
                                  profileController.getMyCurrency();

                                  packagesController.getPackages();
                                }),
                            const SizedBox(height: 20),
                            SettingsReusedWidgets.inputFeildCommon(
                                hintText: 'Package Description',
                                controller: packagesController
                                    .descriptionController.value,
                                inputType: TextInputType.text,
                                obscureText: false,
                                maxLines: 8,
                                validator: Validators.descriptionValidation),
                            const SizedBox(height: 30),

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
