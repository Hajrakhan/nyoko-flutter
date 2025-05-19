import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/widgets/CreateReusedWidget.dart';
import 'package:nyoko/bookings/create-booking/widgets/select-location-screen.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:shimmer/shimmer.dart';

class CreateProposal extends StatefulWidget {
  const CreateProposal({super.key});

  @override
  State<CreateProposal> createState() => _CreateProposalState();
}

class _CreateProposalState extends State<CreateProposal> {
  CreateBookingController createBookingController =
      Get.put(CreateBookingController());
  PhotographerController photographerController =
      Get.put(PhotographerController());
  final yourScrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      createBookingController.getCurrency();

      photographerController.getPhotographerProfileById(
          AuthController().getUserId,
          packageDetailId: null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(),
        body: Obx(
          () => SingleChildScrollView(
            controller: yourScrollController,
            child: GestureDetector(
              onTap: (() => FocusScope.of(context).unfocus()),
              child: photographerController.loading.value == true
                  ? profileLoader()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text('Create New Proposal',
                                style: AppStyles.bodyBold())),
                        Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                                'Fill in the details below to create a new proposal for your client',
                                style: AppStyles.h10SemiBold())),
                        SizedBox(
                          height: 10,
                        ),
                        CreateReusedWidget.errorSuccess(),
                        SizedBox(
                          height: 10,
                        ),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: ColorConsts.kBodyTextColor,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          margin: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          padding: const EdgeInsets.only(top: 8, bottom: 10),
                          width: double.infinity,
                          child: TextFormField(
                              validator: Validators.validateEmail,
                              controller:
                                  createBookingController.emailController.value,
                              keyboardType: TextInputType.text,
                              autofocus: false,
                              onFieldSubmitted: (value) {
                                FocusScope.of(context).nextFocus();
                              },
                              enableSuggestions: false,
                              cursorColor: ColorConsts.kHeadingsAndLogosColor,
                              textInputAction: TextInputAction.next,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                fontFamily: kFontFamily,
                                color: ColorConsts.kHeadingsAndLogosColor,
                              ),
                              decoration: InputDecoration(
                                labelText: TextFieldHint.emailFeildHint,
                                labelStyle: AppStyles.h10SemiBold(),
                                floatingLabelStyle: const TextStyle(
                                  color: ColorConsts.kBodyTextColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14.0,
                                ),
                                alignLabelWithHint: true,
                                isDense: true,
                                contentPadding: const EdgeInsets.only(
                                    left: 20, top: 0, bottom: 5, right: 20),
                                filled: true,
                                counterStyle: const TextStyle(
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                  fontFamily: kFontFamily,
                                  fontWeight: FontWeight.w400,
                                  fontSize: 11,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                              )),
                        ),
                        Container(
                          margin: const EdgeInsets.only(
                              bottom: 10, left: 20, right: 20),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: ColorConsts.kBodyTextColor,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                child: Row(
                                  children: [
                                    CreateReusedWidget.datePicker(context),
                                    CreateReusedWidget.verticalDivider(),
                                    CreateReusedWidget.timePickerWidget(
                                        context,
                                        photographerController
                                            .photographerProfile
                                            .value
                                            .busyHours,
                                        false),
                                  ],
                                ),
                              ),
                              CreateReusedWidget.divider(),
                              CreateReusedWidget.packagedropdown(
                                  photographerController
                                      .photographerProfile.value.bookingItems!),
                            ],
                          ),
                        ),
                        CreateReusedWidget.locationWidget(
                          context,
                          () => onLocationTapApp(
                            context,
                          ),
                        ),
                        CreateReusedWidget.bookingDescriptionWidget(
                          context,
                        ),
                        CreateReusedWidget.paymentMethod(),
                        Container(
                            width: MediaQuery.of(context).size.width,
                            margin: const EdgeInsets.symmetric(
                              horizontal: 20,
                            ),
                            child: buttonCustom(
                                color: ColorConsts.kHeadingsAndLogosColor,
                                title: 'Send Proposal',
                                onPressed: () {
                                  yourScrollController.animateTo(
                                    0.0,
                                    duration: const Duration(seconds: 1),
                                    curve: Curves.easeInOut,
                                  );
                                  createBookingController.createProposal(
                                    context,
                                  );
                                },
                                context: context)),
                        CreateReusedWidget.divider(),
                        CreateReusedWidget.PriceWidget(),
                        const SizedBox(height: 40),
                        AlignmentConstants().bottomPaddingConst(context)
                      ],
                    ),
            ),
          ),
        ));
  }

  Widget profileLoader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Shimmer.fromColors(
          baseColor: ColorConsts.kCardsColor,
          highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
          direction: ShimmerDirection.ltr,
          child: CircleAvatar(
            radius: 45,
            backgroundColor: ColorConsts.kCardsColor.withOpacity(0.5),
            child: const Icon(
              Icons.person,
              color: Colors.white,
              size: 45,
            ),
          ),
        ),
        SizedBox(width: 30),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Shimmer.fromColors(
                baseColor: ColorConsts.kCardsColor,
                highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
                child: Container(
                    color: ColorConsts.kCardsColor, height: 25, width: 200)),
          ],
        )
      ],
    );
  }

  onLocationTapApp(context) => Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => MapScreen(
              myLocation: createBookingController.myLocation.value,
              isMapDragged:
                  createBookingController.location.value == "" ? true : false,
              location: createBookingController.location.value,
              onLocationSelected: (value, _myLocation) {
                String lat = _myLocation.latitude.toString();
                String lng = _myLocation.longitude.toString();
                createBookingController.location.value = value;
                createBookingController.myLocation.value = LatLng(
                    double.parse(lat.length > 9 ? lat.substring(0, 9) : lat),
                    double.parse(lng.length > 9 ? lng.substring(0, 9) : lng));
              })));
}
