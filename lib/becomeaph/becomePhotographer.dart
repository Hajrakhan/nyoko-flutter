import 'dart:io';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/widgets/cover.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/settings/account_settings/screens/change_currency.dart';
import 'package:nyoko/settings/account_settings/screens/delete_account.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:nyoko/settings/profile/widgets/cover_image.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/settings/profile/widgets/portfolio_element.dart';
import 'package:nyoko/settings/profile/widgets/profilepic.dart';
import 'package:nyoko/settings/widgets/reused-widgets.dart';
import 'package:onboarding/onboarding.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:shimmer/shimmer.dart';

class BecomePhotographerScreen extends StatefulWidget {
  final Function()? onPressed;
  const BecomePhotographerScreen({super.key, this.onPressed});

  @override
  State<BecomePhotographerScreen> createState() =>
      _BecomePhotographerScreenState();
}

class _BecomePhotographerScreenState extends State<BecomePhotographerScreen> {
  ProfileController profileController = Get.find();
  PackagesController packagesController = Get.put(PackagesController());
  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);

  String nationalId = '';
  File? portfolio;
  int idCardSize = 0;
  bool portfolioattached = false;
  int portfolioSize = 0;
  bool loading = false;
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: widget.onPressed ??
              () {
                if (currentIndex == 0) {
                  Navigator.pop(context);
                } else if (currentIndex == 3) {
                  //pop two screens
                  Navigator.pop(context);
                  Navigator.pop(context);
                } else {
                  setState(() {
                    currentIndex = currentIndex - 1;
                  });
                }
              },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close,
                color: ColorConsts.kHeadingsAndLogosColor),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Onboarding(
        startPageIndex: currentIndex,
        pages: [
          editProfile(),
          portfolioUplaod(),
          addPackage(),
          submitProfile(),
          success()
        ],
      ),
    );
  }

  PageModel addPackage() {
    return PageModel(
        widget: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
          onTap: (() => FocusScope.of(context).unfocus()),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Obx(() => Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ReusedWidgets.headingWidget('Add Package'),
                    const SizedBox(height: 10),
                    const Text(
                      'Elevate your presence by adding a package to showcase your profile',
                      style: TextStyle(
                        color: ColorConsts.kBodyTextColor,
                        fontSize: 14,
                        fontFamily: kFontFamily,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    profileController.error.value != ""
                        ? Container(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: InfoWidget(
                              content: profileController.error.value,
                              type: profileController.isError.value == true
                                  ? AppString.error
                                  : AppString.success,
                            ),
                          )
                        : const SizedBox.shrink(),
                    Form(
                      key: packagesController.formKey,
                      child: SingleChildScrollView(
                          child: SingleChildScrollView(
                        child: Container(
                          padding: EdgeInsets.only(
                              bottom: MediaQuery.of(context).viewInsets.bottom),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 10),
                              packagesController.error.value != ""
                                  ? Container(
                                      padding:
                                          const EdgeInsets.only(bottom: 10),
                                      child: InfoWidget(
                                        content: packagesController.error.value,
                                        type:
                                            packagesController.isError.value ==
                                                    true
                                                ? AppString.error
                                                : AppString.success,
                                      ),
                                    )
                                  : const SizedBox.shrink(),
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
                                        Container(
                                          height: AlignmentConstants
                                              .packageImageHeight,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                                AlignmentConstants
                                                    .borderRadius),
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
                                                label: const Text(
                                                  "Category",
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w400,
                                                    color: ColorConsts
                                                        .kBodyTextColor,
                                                  ),
                                                ),
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          AlignmentConstants
                                                              .borderRadius),
                                                  borderSide: const BorderSide(
                                                    color: ColorConsts
                                                        .kInputFieldColor,
                                                  ),
                                                ),
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderSide: const BorderSide(
                                                      color: ColorConsts
                                                          .kCardsColor,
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
                                              items: packagesController
                                                  .catagories
                                                  .map((e) => DropdownMenuItem<
                                                          BookingCatagory>(
                                                        value: e,
                                                        child: Text(
                                                          e.name,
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
                                            )
                                          : Shimmer.fromColors(
                                              baseColor: Colors.black26,
                                              highlightColor: Colors.grey[300]!,
                                              child: Container(
                                                width: double.infinity,
                                                height: 60,
                                                decoration: const BoxDecoration(
                                                  color:
                                                      ColorConsts.kCardsColor,
                                                  borderRadius:
                                                      BorderRadius.all(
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
                                  controller:
                                      packagesController.titleController.value,
                                  maxLength: 100,
                                  inputType: TextInputType.text,
                                  obscureText: false,
                                  validator: Validators.titleValidation),
                              inputField(
                                  title: 'Package Description',
                                  controller: packagesController
                                      .descriptionController.value,
                                  inputType: TextInputType.text,
                                  obscureText: false,
                                  maxLines: 5,
                                  maxLength: 500,
                                  validator: Validators.descriptionValidation),
                              //price Feild with trailing icon

                              inputField(
                                title: 'Price Per Hour',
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
                                            AppStyles.mediumBoldBody().copyWith(
                                          color: ColorConsts
                                              .kHeadingsAndLogosColor,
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
                              //A feild to search for a location
                              //hide the feild is locationids is not empty
                              packagesController.locationIds.isEmpty
                                  ? Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 20),
                                      child: inputField(
                                          title: 'Search Location',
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
                                            packagesController
                                                    .predictions.value =
                                                await places
                                                    .findAutocompletePredictions(
                                              value,
                                            );
                                          },
                                          validator:
                                              Validators.locationValidation),
                                    )
                                  : const SizedBox(),

                              packagesController.predictions.value.predictions
                                          .isNotEmpty &&
                                      packagesController.locations.isEmpty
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
                              //show locations selected in chips
                              Wrap(
                                spacing: 10,
                                children: List.from(
                                  packagesController.locations.value.map(
                                    (e) => Chip(
                                      backgroundColor:
                                          ColorConsts.kBackgroundColor,
                                      shape: RoundedRectangleBorder(
                                        side: const BorderSide(
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor),
                                        borderRadius: BorderRadius.circular(
                                            AlignmentConstants.borderRadius),
                                      ),
                                      label: Text(
                                        '${e.address}',
                                        style: const TextStyle(
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600),
                                      ),
                                      deleteIcon: const Icon(
                                        Icons.cancel_outlined,
                                        size: 16,
                                        color:
                                            ColorConsts.kHeadingsAndLogosColor,
                                      ),
                                      onDeleted: () {
                                        packagesController.deleteLocation(e);
                                      },
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),
                              //button to  submit the form
                              buttonCustom(
                                  context: context,
                                  title: 'Submit',
                                  onPressed: () => packagesController
                                      .createPackage(context, pop: false)),
                              const SizedBox(
                                height: 20,
                              ),
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (packagesController.packages.isEmpty) {
                                      showSnackBar(
                                          "Please fill all the required fields and submit your package",
                                          false,
                                          context);
                                    } else {
                                      setState(() {
                                        currentIndex = 3;
                                      });
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        ColorConsts.kPrimaryButtonColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          AlignmentConstants.borderRadius),
                                    ),
                                  ),
                                  child: const Text(
                                    'Next',
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: ColorConsts.blackColor,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: kFontFamily,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )),
                    ),
                  ],
                )),
          )),
    ));
  }

  PageModel submitProfile() {
    return PageModel(
        widget: SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            //pie chart
            Container(
              height: 140, // Adjust the height as needed
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/charts/checklist_100.png'),
                  fit: BoxFit.fitHeight,
                ),
              ),
            ),
            const SizedBox(
              width: 243,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5),
                    child: Text(
                      '0',
                      style: TextStyle(
                          color: ColorConsts.kHeadingsAndLogosColor,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w400,
                          fontSize: 12),
                    ),
                  ),
                  Text(
                    'Complete',
                    style: TextStyle(
                        color: ColorConsts.kBodyTextColor,
                        fontFamily: kFontFamily,
                        fontWeight: FontWeight.w600,
                        fontSize: 12),
                  ),
                  Text(
                    '200',
                    style: TextStyle(
                        color: ColorConsts.kHeadingsAndLogosColor,
                        fontFamily: kFontFamily,
                        fontWeight: FontWeight.w400,
                        fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 60),
            getFields("Complete your profile", true),
            getFields("Upload Portfolio Images", true),
            getFields("Add atleast 1 package", false),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () async {
                  String status = await profileController.becomePhotographer();
                  if (status == "success") {
                    setState(() {
                      currentIndex = 4;
                    });
                  } else {
                    showSnackBar(status, false, context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConsts.kPrimaryButtonColor,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AlignmentConstants.borderRadius),
                  ),
                ),
                child: const Text(
                  'Submit',
                  style: TextStyle(
                    fontSize: 15,
                    color: ColorConsts.blackColor,
                    fontWeight: FontWeight.w800,
                    fontFamily: kFontFamily,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ));
  }

  Widget getFields(String? text, bool? requrid) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: GestureDetector(
        onTap: () async {},
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const SizedBox(
              width: 20,
            ),
            SvgPicture.asset(
              'assets/icons/checkbox.svg',
              height: 25,
              width: 27,
            ),
            const SizedBox(width: 16),
            Text(
              text!,
              style: const TextStyle(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w500,
                  fontSize: 16),
            ),
            if (requrid == true) // Show red asterisk if required
              const Text(
                ' *',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
          ],
        ),
      ),
    );
  }

  PageModel editProfile() {
    return PageModel(
        widget: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
          onTap: (() => FocusScope.of(context).unfocus()),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Obx(() => Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ReusedWidgets.headingWidget('Complete your profile'),
                    const SizedBox(height: 10),
                    const Center(
                      child: Text(
                        'Please ensure that your profile is complete for review and evaluation.',
                        style: TextStyle(
                          color: ColorConsts.kBodyTextColor,
                          fontSize: 14,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    profileController.error.value != ""
                        ? Container(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: InfoWidget(
                              content: profileController.error.value,
                              type: profileController.isError.value == true
                                  ? AppString.error
                                  : AppString.success,
                            ),
                          )
                        : const SizedBox.shrink(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        textfieldHeading('Profile Photo', true),
                        TextButton(
                          onPressed: () =>
                              profileController.uploadProfileImage(context),
                          child: const Text(
                            'Edit Photo',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    profilePic(
                      url: profileController.profile.value.profileImage ?? '',
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        textfieldHeading('Cover Photo', true),
                        TextButton(
                          onPressed: () =>
                              profileController.uploadCoverPhoto(context),
                          child: const Text(
                            'Edit Photo',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    coverPic(
                        url: profileController.profile.value.coverImage ?? ''),
                    const SizedBox(
                      height: 20,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Form(
                        key: profileController.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            inputField(
                                title: "First Name",
                                showCounter: true,
                                controller: profileController.firstName,
                                inputType: TextInputType.name,
                                maxLength: 30,
                                obscureText: false,
                                validator: Validators.validateFirstName,
                                required: true),

                            const SizedBox(
                              height: 10,
                            ),
                            inputField(
                                title: "Last Name",
                                controller: profileController.lastName,
                                showCounter: true,
                                maxLength: 30,
                                inputType: TextInputType.name,
                                obscureText: false,
                                validator: Validators.validateLastName,
                                required: true),

                            const SizedBox(
                              height: 10,
                            ),
                            //home town

                            inputField(
                                showCounter: true,
                                title: 'Home Address',
                                controller: profileController.homeAdress,
                                maxLength: 100,
                                inputType: TextInputType.text,
                                obscureText: false,
                                validator: Validators.addressValidation,
                                required: true),
                            const SizedBox(
                              height: 10,
                            ),
                            //phone

                            inputField(
                                title: "About You",
                                showCounter: true,
                                controller: profileController.bioController,
                                context: context,
                                maxLines: 3,
                                minLines: 3,
                                maxLength: 500,
                                inputType: TextInputType.text,
                                obscureText: false,
                                required: true,
                                validator: Validators.bioValidation),

                            const SizedBox(
                              height: 10,
                            ),
                            InkWell(
                              onTap: () async {
                                if (nationalId == '') {
                                  bool? temp =
                                      await checkForPermissions(context);
                                  if (temp == true) {
                                    ImagePicker()
                                        .pickImage(
                                            source: ImageSource.gallery,
                                            requestFullMetadata: false)
                                        .then((value) async {
                                      if (value != null) {
                                        EasyLoading.show(status: "Uploading");
                                        String status =
                                            await ProfileController()
                                                .uplaodIdCard(value.path);
                                        EasyLoading.dismiss();
                                        if (status == "success") {
                                          setState(() {
                                            nationalId = value.path;
                                          });
                                          showSnackBar("ID card uploaded", true,
                                              context);
                                        } else {
                                          showSnackBar(status, false, context);
                                        }
                                      }
                                    });
                                  }
                                }
                              },
                              child: Container(
                                width: MediaQuery.of(context).size.width * 0.9,
                                decoration: BoxDecoration(
                                  color: ColorConsts.kCardsColor,
                                  borderRadius: BorderRadius.circular(
                                      AlignmentConstants.borderRadius),
                                  //dash border
                                  border: Border.all(
                                      color: ColorConsts.kCardsColor,
                                      width: 2,
                                      style: BorderStyle.solid),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      nationalId == ""
                                          ? const Row(
                                              children: [
                                                Text(
                                                  "Upload ID card",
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
                                            )
                                          : const Row(
                                              children: [
                                                Text(
                                                  "ID attached",
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w600,
                                                    fontFamily: kFontFamily,
                                                    color: Colors.grey,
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
                                      nationalId == ""
                                          ? const Icon(
                                              Icons.upload,
                                              size: 30,
                                              color: ColorConsts.kBodyTextColor,
                                            )
                                          : const Icon(Icons.check,
                                              size: 25,
                                              color: ColorConsts
                                                  .kAcceptButtonColor),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(
                              height: 20,
                            ),
                            InkWell(
                              onTap: () async {
                                bool? temp = await checkForPermissions(context);
                                if (temp == true) {
                                  FilePickerResult? result =
                                      await FilePicker.platform.pickFiles();

                                  if (result != null) {
                                    String status = await ProfileController()
                                        .uplaodPortfolioPdf(
                                            result.files.single.path!);
                                    EasyLoading.dismiss();

                                    if (status == "success") {
                                      portfolio =
                                          File(result.files.single.path!);
                                      setState(() {
                                        portfolioattached = true;
                                      });
                                      showSnackBar(
                                          "Portfolio Uploaded", true, context);
                                    } else {
                                      showSnackBar(status, false, context);
                                    }
                                  }
                                }
                              },
                              child: Container(
                                width: MediaQuery.of(context).size.width * 0.9,
                                decoration: BoxDecoration(
                                  color: ColorConsts.kCardsColor,
                                  borderRadius: BorderRadius.circular(
                                      AlignmentConstants.borderRadius),
                                  //dash border
                                  border: Border.all(
                                      color: ColorConsts.kCardsColor,
                                      width: 2,
                                      style: BorderStyle.solid),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      portfolio == ""
                                          ? const Text(
                                              "Upload Portfolio(pdf)",
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w400,
                                                color:
                                                    ColorConsts.kBodyTextColor,
                                              ),
                                            )
                                          : const Text(
                                              "Portfolio attached",
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: kFontFamily,
                                                color: Colors.grey,
                                              ),
                                            ),
                                      portfolio == null
                                          ? const Icon(
                                              Icons.upload,
                                              size: 30,
                                              color: ColorConsts.kBodyTextColor,
                                            )
                                          : const Icon(
                                              Icons.check,
                                              size: 25,
                                              weight: 700,
                                              color: ColorConsts
                                                  .kAcceptButtonColor,
                                            ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 20,
                            ),

                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: ElevatedButton(
                                onPressed: () {
                                  if (nationalId == "") {
                                    showSnackBar(
                                        "Please fill all the required fields",
                                        false,
                                        context);
                                  } else {
                                    profileController.editProfile(context);
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      ColorConsts.kPrimaryButtonColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        AlignmentConstants.borderRadius),
                                  ),
                                ),
                                child: const Text(
                                  'Submit',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: ColorConsts.blackColor,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: kFontFamily,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(
                              height: 20,
                            ),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: ElevatedButton(
                                onPressed: () {
                                  if (profileController.profile.value.profileImage == "" ||
                                      profileController
                                              .profile.value.coverImage ==
                                          "" ||
                                      profileController.profile.value.firstName ==
                                          "" ||
                                      profileController.profile.value.lastName ==
                                          "" ||
                                      profileController
                                              .profile.value.homeLocation ==
                                          "" ||
                                      profileController.profile.value.about ==
                                          "" ||
                                      nationalId == "") {
                                    showSnackBar(
                                        "Please fill all the required fields and submit your profile",
                                        false,
                                        context);
                                  } else {
                                    setState(() {
                                      currentIndex = 1;
                                    });
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      ColorConsts.kPrimaryButtonColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        AlignmentConstants.borderRadius),
                                  ),
                                ),
                                child: const Text(
                                  'Next',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: ColorConsts.blackColor,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: kFontFamily,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(
                              height: 50,
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                )),
          )),
    ));
  }

  PageModel portfolioUplaod() {
    return PageModel(
        widget: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReusedWidgets.headingWidget('Upload your portfolio'),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                'Lastly, ensure that your portfolio is submitted for review and evaluation.',
                style: TextStyle(
                  color: ColorConsts.kBodyTextColor,
                  fontSize: 14,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            const SizedBox(
              height: 20,
            ),

            Obx(
              () => profileController.portfolioController.error.value != ""
                  ? InfoWidget(
                      content:
                          profileController.portfolioController.error.value,
                      type:
                          profileController.portfolioController.isError.value ==
                                  true
                              ? AppString.error
                              : AppString.success,
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 20),
            Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  profileController.portfolioController.portfolio.length == 0
                      ? TextButton(
                          onPressed: () async {
                            profileController.portfolioController.error.value =
                                "";
                            profileController
                                .portfolioController.isError.value = false;

                            profileController.portfolioController
                                .uploadPortfolio(context);
                          },
                          child: Container(
                            height: 200,
                            width: double.infinity,
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: ColorConsts.kCardsColor,
                              borderRadius: BorderRadius.circular(20),
                              //dash border
                              border: Border.all(
                                  color: ColorConsts.kCardsColor,
                                  width: 2,
                                  style: BorderStyle.solid),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_box_outlined,
                                  color: ColorConsts.kBodyTextColor,
                                  size: 50,
                                ),
                                Text(
                                  'Add Portfolio',
                                  style: TextStyle(
                                    color: ColorConsts.kBodyTextColor,
                                    fontSize: 16,
                                    fontFamily: kFontFamily,
                                  ),
                                ),
                                Center(
                                  child: Text(
                                    'Add a new photo by clicking here ',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: ColorConsts.kBodyTextColor,
                                      fontSize: 12,
                                      fontFamily: kFontFamily,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: profileController
                                  .portfolioController.portfolio.length +
                              1,
                          padding: const EdgeInsets.only(top: 10),
                          gridDelegate: //auto increase the main axis count
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 300,
                            childAspectRatio: 1 / 1,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20,
                          ),
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              //if the porttfolio is more then 10 do not show the add button
                              if (profileController
                                      .portfolioController.portfolio.length >=
                                  10) {
                                return Container(
                                  height: 200,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: ColorConsts.kCardsColor,
                                    borderRadius: BorderRadius.circular(
                                        AlignmentConstants.borderRadius),
                                    //dash border
                                    border: Border.all(
                                        color: ColorConsts.kCardsColor,
                                        width: 2,
                                        style: BorderStyle.solid),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'You can upload only 10 photos on your portfolio.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: ColorConsts.kBodyTextColor,
                                        fontSize: 12,
                                        fontFamily: kFontFamily,
                                      ),
                                    ),
                                  ),
                                );
                              }
                              return TextButton(
                                onPressed: () async {
                                  profileController.portfolioController
                                      .uploadPortfolio(context);
                                  profileController
                                      .portfolioController.error.value = "";
                                },
                                child: Container(
                                  height: 200,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: ColorConsts.kCardsColor,
                                    borderRadius: BorderRadius.circular(20),
                                    //dash border
                                    border: Border.all(
                                        color: ColorConsts.kCardsColor,
                                        width: 2,
                                        style: BorderStyle.solid),
                                  ),
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.add_box_outlined,
                                        color: ColorConsts.kBodyTextColor,
                                        size: 50,
                                      ),
                                      Text(
                                        'Add Portfolio',
                                        style: TextStyle(
                                          color: ColorConsts.kBodyTextColor,
                                          fontSize: 16,
                                          fontFamily: kFontFamily,
                                        ),
                                      ),
                                      Center(
                                        child: Text(
                                          'Add a new photo by clicking here ',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: ColorConsts.kBodyTextColor,
                                            fontSize: 12,
                                            fontFamily: kFontFamily,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                            return GestureDetector(
                              onTap: () {
                                showDialog(
                                    barrierColor: Colors.black.withOpacity(0.6),
                                    context: context,
                                    builder: (context) {
                                      int? _currentIndex = profileController
                                          .portfolioController.portfolio
                                          .indexWhere((element) =>
                                              element.id ==
                                              profileController
                                                  .portfolioController
                                                  .portfolio[index - 1]
                                                  .id);

                                      return StatefulBuilder(
                                          builder: (context, setState) {
                                        return Stack(
                                          children: [
                                            BackdropFilter(
                                              filter: ImageFilter.blur(
                                                  sigmaX: 5.0, sigmaY: 5.0),
                                              child: AlertDialog(
                                                insetPadding:
                                                    const EdgeInsets.only(
                                                        left: 21,
                                                        right: 21,
                                                        bottom: 120,
                                                        top: 10),
                                                contentPadding:
                                                    const EdgeInsets.all(0),
                                                content: Stack(
                                                  alignment: Alignment.center,
                                                  children: [
                                                    Positioned(
                                                      child: Container(
                                                        width: 300,
                                                        height: 350,
                                                        color: ColorConsts
                                                            .kBackgroundColor,
                                                        child:
                                                            CachedNetworkImage(
                                                          imageUrl: profileController
                                                              .portfolioController
                                                              .portfolio[
                                                                  _currentIndex!]
                                                              .file,
                                                          fit: BoxFit
                                                              .contain, // Use BoxFit.contain to center and prevent stretching
                                                          width: MediaQuery.of(
                                                                      context)
                                                                  .size
                                                                  .width *
                                                              0.95,
                                                        ),
                                                      ),
                                                    ),
                                                    Positioned(
                                                      left: 0,
                                                      child: IconButton(
                                                        icon: const Icon(
                                                          Icons.arrow_back_ios,
                                                          size: 20,
                                                          color: ColorConsts
                                                              .kHeadingsAndLogosColor,
                                                        ),
                                                        onPressed: () {
                                                          setState(() {
                                                            _currentIndex =
                                                                ((_currentIndex! -
                                                                        1) %
                                                                    profileController
                                                                        .portfolioController
                                                                        .portfolio
                                                                        .length);
                                                          });
                                                        },
                                                      ),
                                                    ),
                                                    Positioned(
                                                      right: 0,
                                                      child: IconButton(
                                                        icon: const Icon(
                                                          Icons
                                                              .arrow_forward_ios,
                                                          size: 20,
                                                          color: ColorConsts
                                                              .kHeadingsAndLogosColor,
                                                        ),
                                                        onPressed: () {
                                                          setState(() {
                                                            _currentIndex =
                                                                ((_currentIndex! +
                                                                        1) %
                                                                    profileController
                                                                        .portfolioController
                                                                        .portfolio
                                                                        .length);
                                                          });
                                                        },
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      });
                                    });
                              },
                              child: PortfolioElement(
                                url: profileController.portfolioController
                                    .portfolio[index - 1].file,
                                thumbnail: profileController.portfolioController
                                        .portfolio[index - 1].thumbnail ??
                                    '',
                                id: profileController
                                    .portfolioController.portfolio[index - 1].id
                                    .toString(),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),

            // FutureBuilder(
            //     future: profileController.portfolioController.getPortfolioBe(),
            //     builder: (cib, snapshot) {
            //       return Obx(() => getFields(
            //               "Upload Portfolio images",
            //               profileController.portfolioController.portfolio.value.isNotEmpty,
            //               true, () {
            //             PersistentNavBarNavigator.pushNewScreen(context,
            //                 screen: ProfileScreen(
            //                   currentIndex: 2,
            //                 ));
            //           }));
            //     }),
            // getFields("Upload portfolio pdf", portfolioattached, false,
            //     () async {
            //   bool? temp = await checkForPermissions(context);
            //   if (temp == true) {
            //     FilePickerResult? result =
            //         await FilePicker.platform.pickFiles();

            //     if (result != null) {
            //       setState(() {
            //         portfolioattached = true;
            //       });
            //       portfolio = File(result.files.single.path!);
            //     } else {
            //       // User canceled the picker
            //     }
            //   }
            // }),
            const SizedBox(height: 48),
            buttonCustom(
                context: context,
                title: 'Next',
                onPressed: () async {
                  if (profileController.portfolioController.portfolio.isEmpty) {
                    showSnackBar("Please upload atleast 1 images to portfolio",
                        false, context);
                  } else {
                    setState(() {
                      currentIndex = 2;
                    });
                  }
                  // if (profileController.portfolioController.portfolio.isEmpty) {
                  //   profileController.portfolioController.error.value = "Upload Profile Images";
                  //   profileController.portfolioController.isError.value = true;
                  // } else {
                  //   EasyLoading.show(status: 'Submitting');
                  //   String status = "";
                  //   if (portfolio == null) {
                  //     status = await ProfileController()
                  //         .becomePhotographer(nationalId, null);
                  //   } else {
                  //     status = await ProfileController().becomePhotographer(
                  //       nationalId,
                  //       portfolio!.path,
                  //     );
                  //   }
                  //   EasyLoading.dismiss();

                  //   if (status == "success") {
                  //     setState(() {
                  //       currentIndex = 2;
                  //     });
                  //   } else {
                  //     profileController.portfolioController.error.value = status;
                  //     profileController.portfolioController.isError.value = true;
                  //   }
                  // }
                }),
            const SizedBox(
              height: 30,
            )
          ],
        ),
      ),
    ));
  }

  PageModel success() {
    return PageModel(
      widget: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingsReusedWidgets.headingCommon("We are reviewing your ID"),
              const SizedBox(height: 27),
              const Text(
                'Thanks for completing this important step. We will get back to you within 24 hours. ',
                style: TextStyle(
                  color: ColorConsts.kBodyTextColor,
                  fontSize: 16,
                  fontFamily: "latoregular",
                  fontWeight: FontWeight.w400,
                  height: 1.8,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'In the meantime, you can pick up where you left off. ',
                style: TextStyle(
                  color: ColorConsts.kBodyTextColor,
                  fontSize: 16,
                  fontFamily: "latoregular",
                  fontWeight: FontWeight.w400,
                  height: 1.8,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 48),
              buttonCustom(
                context: context,
                title: 'Done',
                onPressed: () async {
                  //pop two screens
                  GoRouter.of(context).push('/bottombarnew/${0}');
                },
              ),
              const SizedBox(
                height: 30,
              )
            ],
          ),
        ),
      ),
    );
  }
}
