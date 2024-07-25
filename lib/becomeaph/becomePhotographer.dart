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
  final ScrollController _scrollController = ScrollController();
  final RegExp urlRegex = RegExp(r'^(?:[a-z]+:)?//', caseSensitive: false);

  @override
  void initState() {
    super.initState();
  }

  bool profileCompleted = false;
  bool packageAdded = false;
  bool idcardUploaded = false;

  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);
  String nationalId = '';
  File? portfolio;
  int currentIndex = 0;
  bool portfolioattached = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            profileController.error.value = "";
            packagesController.error.value = "";
            profileController.portfolioController.error.value = "";
            profileController.isError.value = false;
            packagesController.isError.value = false;
            profileController.portfolioController.isError.value = false;
            profileController.initializeController();

            if (currentIndex == 0) {
              Navigator.pop(context);
              Navigator.pop(context);
            } else {
              setState(() {
                currentIndex = 0;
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
        onPageChange: (i) {
          profileController.error.value = "";
          packagesController.error.value = "";
          profileController.portfolioController.error.value = "";
          profileController.isError.value = false;
          packagesController.isError.value = false;
          profileController.portfolioController.isError.value = false;
        },
        pages: [
          checklist(),
          editProfile(),
          portfolioUplaod(),
          addPackage(),
          idCard(),
          success(context)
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
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Obx(() => Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ReusedWidgets.headingWidget('Add a Package'),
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
                                  validator: Validators.titleValidation,
                                  required: true),
                              const SizedBox(height: 12),

                              inputField(
                                  title: 'Package Description',
                                  controller: packagesController
                                      .descriptionController.value,
                                  inputType: TextInputType.text,
                                  obscureText: false,
                                  maxLines: 5,
                                  maxLength: 500,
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
                              packagesController.locationIds.value == -1
                                  ? Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 20),
                                      child: inputField(
                                          title: 'Search Location',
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
                                            onTap: () => {
                                                  if (packagesController
                                                          .packages[0]
                                                          .bookingItem!
                                                          .id !=
                                                      null)
                                                    {
                                                      packagesController
                                                          .onLocationUpdated(
                                                              packagesController
                                                                      .predictions
                                                                      .value
                                                                      .predictions[
                                                                  index],
                                                              0)
                                                    }
                                                  else
                                                    {
                                                      packagesController
                                                          .onLocationSelected(
                                                              context, index)
                                                    }
                                                });
                                      },
                                    )
                                  : const SizedBox(),
                              //show locations selected in chips

                              packagesController.locationIds.value == -1
                                  ? SizedBox()
                                  : Chip(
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
                                        '${packagesController.location.value.address}',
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
                                        packagesController.deleteLocation(
                                            packagesController.location.value);
                                      },
                                    ),

                              const SizedBox(height: 20),
                              //button to  submit the form
                              buttonCustom(
                                  context: context,
                                  title: 'Submit',
                                  onPressed: () async {
                                    bool status = false;
                                    _scrollToTop();
                                    if (packagesController
                                            .packages[0].bookingItem!.id !=
                                        null) {
                                      status = await packagesController
                                          .updatePackage(
                                              pop: false, context, 0);
                                    } else {
                                      status = await packagesController
                                          .createPackage(context, pop: false);
                                    }
                                    if (status == true) {
                                      EasyLoading.showSuccess("Package added");

                                      setState(() {
                                        currentIndex = 4;
                                      });
                                    }
                                  }),
                              const SizedBox(
                                height: 20,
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

  PageModel checklist() {
    return PageModel(
        widget: SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Obx(() => Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                //pie chart
                getImage(),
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
                        '100',
                        style: TextStyle(
                            color: ColorConsts.kHeadingsAndLogosColor,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w400,
                            fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                const Text(
                  'Complete these steps to become a photographer',
                  style: TextStyle(
                      color: ColorConsts.kBodyTextColor,
                      fontFamily: kFontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 15),
                ),
                const SizedBox(height: 20),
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
                const SizedBox(height: 10),

                profileController.isLoading.value == true
                    ? loadin()
                    : getFields(
                        "Complete Your Profile",
                        profileController.profile.value.profileImage == "" ||
                                profileController.profile.value.coverImage ==
                                    "" ||
                                profileController.profile.value.firstName ==
                                    "" ||
                                profileController.profile.value.lastName ==
                                    "" ||
                                profileController.profile.value.homeLocation ==
                                    "" ||
                                profileController.profile.value.about == ""
                            ? false
                            : true,
                        () {
                          setState(() {
                            currentIndex = 1;
                          });
                        },
                      ),
                profileController.isLoading.value == true
                    ? loadin()
                    : getFields(
                        "Upload Portfolio Images",
                        profileController.portfolioController.portfolio.isEmpty
                            ? false
                            : true, () {
                        setState(() {
                          currentIndex = 2;
                        });
                      }),
                packagesController.isLoading.value == true
                    ? loadin()
                    : getFields("Add a Package",
                        packagesController.packages.isNotEmpty ? true : false,
                        () {
                        if (packagesController.packages.value.isNotEmpty) {
                          packagesController.initializeEditPackage(0);
                        }
                        setState(() {
                          currentIndex = 3;
                        });
                      }),
                profileController.isLoading.value == true
                    ? loadin()
                    : getFields(
                        "Verify Your Identity",
                        profileController.profile.value.idCard != null ||
                                nationalId != ""
                            ? true
                            : false, () {
                        setState(() {
                          currentIndex = 4;
                        });
                      }),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () async {
                      print(profileController.profile.value.profileImage ==
                              "" &&
                          profileController.profile.value.coverImage == "" &&
                          profileController.profile.value.firstName == "" &&
                          profileController.profile.value.lastName == "" &&
                          profileController.profile.value.homeLocation == "" &&
                          profileController.profile.value.about == "" &&
                          profileController
                              .portfolioController.portfolio.isNotEmpty &&
                          packagesController.packages.isNotEmpty &&
                          profileController.profile.value.cardAttached!);
                      if (profileController.profile.value.profileImage != "" &&
                          profileController.profile.value.coverImage != "" &&
                          profileController.profile.value.firstName != "" &&
                          profileController.profile.value.lastName != "" &&
                          profileController.profile.value.homeLocation != "" &&
                          profileController.profile.value.about != "" &&
                          profileController
                              .portfolioController.portfolio.isNotEmpty &&
                          packagesController.packages.isNotEmpty &&
                          profileController.profile.value.cardAttached!) {
                        String status =
                            await profileController.becomePhotographer();
                        if (status == "success") {
                          setState(() {
                            currentIndex = 5;
                          });
                        } else {
                          profileController.error.value = status;
                          profileController.isError.value = true;
                        }
                      } else {
                        profileController.error.value =
                            "Please ensure you fill in all mandatory details correctly and try again.";
                        profileController.isError.value = true;
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConsts.kPrimaryButtonColor,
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
              ],
            )),
      ),
    ));
  }

  Widget getFields(String? text, bool? complete, Function onPressed) {
    return TextButton(
      onPressed: () {
        _scrollToTop();
        onPressed();
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(
            width: 20,
          ),
          complete == true
              ? SvgPicture.asset(
                  'assets/icons/checkbox.svg',
                  height: 25,
                  width: 27,
                )
              : SvgPicture.asset(
                  'assets/icons/checkbox_unchecked.svg',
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
    );
  }

  PageModel editProfile() {
    return PageModel(
        widget: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
          onTap: (() => FocusScope.of(context).unfocus()),
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Obx(() => Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ReusedWidgets.headingWidget('Complete Your Profile'),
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
                                    } else {}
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
                                      portfolio != null ||
                                              profileController.profile.value
                                                      .pdfAttached ==
                                                  true
                                          ? const Text(
                                              "Portfolio PDF Attached ",
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: kFontFamily,
                                                color: Colors.grey,
                                              ),
                                            )
                                          : const Text(
                                              "Upload Portfolio PDF",
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w400,
                                                color:
                                                    ColorConsts.kBodyTextColor,
                                              ),
                                            ),
                                      portfolio != null ||
                                              profileController.profile.value
                                                      .pdfAttached ==
                                                  true
                                          ? const Icon(
                                              Icons.check,
                                              size: 25,
                                              weight: 700,
                                              color: ColorConsts
                                                  .kAcceptButtonColor,
                                            )
                                          : const Icon(
                                              Icons.upload,
                                              size: 30,
                                              color: ColorConsts.kBodyTextColor,
                                            )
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
                                onPressed: () async {
                                  bool status = await profileController
                                      .editProfile(context,
                                          goBackToFirstTab: false);
                                  if (status == true) {
                                    profileController.isError.value = false;
                                    profileController.error.value = "";

                                    EasyLoading.showSuccess(
                                        "Your profile has been updated successfully.");
                                    await Future.delayed(Duration(seconds: 2));
                                    EasyLoading.dismiss();
                                    setState(() {
                                      currentIndex = 2;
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
            ReusedWidgets.headingWidget('Upload Your Portfolio '),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                'Upload up to 10 of your best images that will be shown in your portfolio',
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
                  profileController.portfolioController.portfolio.isEmpty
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
                                  'Upload Portfolio Images',
                                  style: TextStyle(
                                    color: ColorConsts.kBodyTextColor,
                                    fontSize: 16,
                                    fontFamily: kFontFamily,
                                  ),
                                ),
                                Center(
                                  child: Text(
                                    'Upload images by clicking here',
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
                              return GestureDetector(
                                onTap: () async {
                                  profileController.portfolioController
                                      .uploadPortfolio(context);
                                  profileController
                                      .portfolioController.error.value = "";
                                },
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 5),
                                  height: 210,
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
                                      SizedBox(height: 10),
                                      Center(
                                        child: Text(
                                          'Upload Images',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: ColorConsts.kBodyTextColor,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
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
                  const SizedBox(
                    height: 20,
                  ),
                  buttonCustom(
                      context: context,
                      title: 'Submit',
                      onPressed: () {
                        _scrollToTop();
                        if (profileController
                            .portfolioController.portfolio.isNotEmpty) {
                          if (packagesController.packages.value.isNotEmpty) {
                            packagesController.initializeEditPackage(0);
                          }

                          setState(() {
                            currentIndex = 3;
                          });
                        } else {
                          profileController.portfolioController.error.value =
                              "Please upload at least one photo to your portfolio and try again.";
                          profileController.portfolioController.isError.value =
                              true;
                        }
                      }),
                ],
              ),
            ),

            // }),
            const SizedBox(height: 48),
          ],
        ),
      ),
    ));
  }

  Widget getImage() {
    return Obx(() {
      String s = ''; // Default image
      int trueConditions = 0;

      bool profileCompleted =
          profileController.profile.value.profileImage != "" &&
              profileController.profile.value.coverImage != "" &&
              profileController.profile.value.firstName != "" &&
              profileController.profile.value.lastName != "" &&
              profileController.profile.value.homeLocation != "" &&
              profileController.profile.value.about != "";

      bool portfolioNotEmpty =
          profileController.portfolioController.portfolio.isNotEmpty;
      bool cardAttached = profileController.profile.value.cardAttached ?? false;
      bool packagesNotEmpty = packagesController.packages.isNotEmpty;

      if (profileCompleted) trueConditions++;
      if (portfolioNotEmpty) trueConditions++;
      if (cardAttached) trueConditions++;
      if (packagesNotEmpty) trueConditions++;

      if (trueConditions == 4) {
        s = 'assets/charts/checklist_100.png';
      } else if (trueConditions == 3) {
        s = 'assets/charts/checklist_75.png';
      } else if (trueConditions == 2) {
        s = 'assets/charts/checklist_50.png';
      } else if (trueConditions == 1) {
        s = 'assets/charts/checklist_25.png';
      } else if (trueConditions == 0) {
        s = 'assets/charts/checklist_0.png';
      }

      return Container(
        height: 140, // Adjust the height as needed
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(s),
            fit: BoxFit.fitHeight,
          ),
        ),
      );
    });
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0.0,
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
    );
  }

  PageModel idCard() {
    return PageModel(
        widget: SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReusedWidgets.headingWidget('Upload ID Card '),
            const SizedBox(height: 10),
            Center(
              child: Text(
                  'Ensure your ID card is included for documentation and verification purposes. This helps us check that you are really you.',
                  style: AppStyles.smallBody(ColorConsts.kBodyTextColor)),
            ),
            const SizedBox(height: 20),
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
            const SizedBox(height: 10),
            Stack(
              children: [
                nationalId != ""
                    ? Container(
                        height: 250,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          image: DecorationImage(
                            image: nationalId == ''
                                ? const AssetImage(
                                    'assets/idacrd-placeholder.png')
                                : FileImage(File(nationalId)) as ImageProvider,
                            fit: BoxFit.fitWidth,
                          ),
                        ),
                      )
                    : profileController.profile.value.idCard != "" &&
                            profileController.profile.value.idCard != null
                        ? Container(
                            height: 250,
                            width: double.infinity,
                            child: CachedNetworkImage(
                                fit: BoxFit.fitWidth,
                                imageUrl:
                                    profileController.profile.value.idCard!))
                        : TextButton(
                            onPressed: () async {
                              bool? temp = await checkForPermissions(context);
                              if (temp == true) {
                                ImagePicker()
                                    .pickImage(
                                        source: ImageSource.gallery,
                                        requestFullMetadata: false)
                                    .then((value) async {
                                  if (value != null) {
                                    EasyLoading.show(status: "Uploading");
                                    String status = await ProfileController()
                                        .uplaodIdCard(value.path);
                                    if (status == "success") {
                                      EasyLoading.showSuccess(
                                          "ID Card has been uploaded successfully.");
                                      await Future.delayed(
                                          Duration(seconds: 2));
                                      EasyLoading.dismiss();
                                      setState(() {
                                        nationalId = value.path;
                                      });
                                      profileController.isError.value = false;
                                      profileController
                                          .profile.value.cardAttached = true;
                                    } else {
                                      profileController.error.value = status;
                                      profileController.isError.value = false;
                                    }
                                  }
                                });
                              }
                            },
                            child: Container(
                              height: 200,
                              width: double.infinity,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 10),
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
                                    'Upload ID Card',
                                    style: TextStyle(
                                      color: ColorConsts.kBodyTextColor,
                                      fontSize: 16,
                                      fontFamily: kFontFamily,
                                    ),
                                  ),
                                  Center(
                                    child: Text(
                                      'Upload ID card by clicking here',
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
                          ),
              ],
            ),
            const SizedBox(height: 20),
            buttonCustom(
                context: context,
                title: "Next",
                // nationalId != "" ||
                //         profileController.profile.value.idCard != null
                //     ? "ID Card Attached"
                //     : 'Upload ID Card',
                onPressed: () async {
                  print(profileController.profile.value.profileImage == "" &&
                      profileController.profile.value.coverImage == "" &&
                      profileController.profile.value.firstName == "" &&
                      profileController.profile.value.lastName == "" &&
                      profileController.profile.value.homeLocation == "" &&
                      profileController.profile.value.about == "" &&
                      profileController
                          .portfolioController.portfolio.isNotEmpty &&
                      packagesController.packages.isNotEmpty &&
                      profileController.profile.value.cardAttached!);
                  if (profileController.profile.value.profileImage != "" &&
                      profileController.profile.value.coverImage != "" &&
                      profileController.profile.value.firstName != "" &&
                      profileController.profile.value.lastName != "" &&
                      profileController.profile.value.homeLocation != "" &&
                      profileController.profile.value.about != "" &&
                      profileController
                          .portfolioController.portfolio.isNotEmpty &&
                      packagesController.packages.isNotEmpty &&
                      profileController.profile.value.cardAttached!) {
                    String status =
                        await profileController.becomePhotographer();
                    if (status == "success") {
                      setState(() {
                        currentIndex = 5;
                      });
                    } else {
                      profileController.error.value = status;
                      profileController.isError.value = true;
                    }
                  } else {
                    setState(() {
                      currentIndex = 0;
                    });
                  }
                }),
            const SizedBox(
              height: 30,
            )
          ],
        ),
      ),
    ));
  }
}

Widget loadin() => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      child: Shimmer.fromColors(
        baseColor: Colors.black26,
        highlightColor: Colors.grey[300]!,
        child: Container(
          width: double.infinity,
          height: 30,
          decoration: const BoxDecoration(
            color: ColorConsts.kCardsColor,
            borderRadius: BorderRadius.all(
              Radius.circular(AlignmentConstants.borderRadius),
            ),
          ),
        ),
      ),
    );
PageModel success(context) {
  return PageModel(
    widget: SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SettingsReusedWidgets.headingCommon(
                "Application Submitted Successfully"),
            const SizedBox(height: 27),
            const Text(
              'Thanks for completing all required steps to become a photographer. We’ll get back to you within 24 hours.',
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
