import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/screens/create-booking-widgets.dart';
import 'package:nyoko/bookings/create-booking/widgets/CreateReusedWidget.dart';
import 'package:nyoko/bookings/create-booking/widgets/create-reused-web-widgets.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/widgets/loading-app.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/bookings/create-booking/widgets/select-location-screen.dart';

import 'package:nyoko/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/random.dart' as js;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:shimmer/shimmer.dart';

class CreateBookingScreen extends StatefulWidget {
  CreateBookingScreen({super.key, required this.id, this.packageDetailId});
  int? packageDetailId;
  int id;

  @override
  State<CreateBookingScreen> createState() => _CreateBookingScreenState();
}

class _CreateBookingScreenState extends State<CreateBookingScreen> {
  CreateBookingController createBookingController =
      Get.put(CreateBookingController());

  PhotographerController photographerController =
      Get.put(PhotographerController());

  final yourScrollController = ScrollController();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      createBookingController.getCurrency();
      photographerController.getPhotographerProfileById(widget.id,
          packageDetailId: widget.packageDetailId);
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return web(context);
      } else {
        return app(context);
      }
    });
  }

  Widget web(context) {
    return Scaffold(
      appBar: MyAppBar(),
      body: Padding(
          padding: const EdgeInsets.only(
            top: 40.0,
          ),
          child: RawScrollbar(
              thumbColor: ColorConsts.kCardsColor,
              radius: const Radius.circular(20),
              thumbVisibility: true,
              controller: yourScrollController,
              thickness: 10,
              trackVisibility: true,
              child: SingleChildScrollView(
                  controller: yourScrollController,
                  child: webWidget(
                    context,
                  )))),
    );
  }

  Widget webWidget(
    context,
  ) {
    return Padding(
        padding: EdgeInsets.only(
            left: AlignmentConstants.getHorizontalPaddingWeb(context),
            right: AlignmentConstants.getHorizontalPaddingWeb(context) + 20),
        child: Obx(() => photographerController.loading.value == true
            ? profileLoader()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: photographerController.loading.value == true
                          ? profileLoader()
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.5,
                                  child: CreateReusedWidget.header(
                                      isWeb: true,
                                      profilePhoto: photographerController
                                          .photographerProfile
                                          .value
                                          .profilePhoto,
                                      name:
                                          '${photographerController.photographerProfile.value.firstName ?? ''} ${photographerController.photographerProfile.value.lastName ?? ''}'),
                                ),
                                if (photographerController.loading.value ==
                                    false)
                                  CreateWebReusedWidget.ratingAndPriceWeb(
                                      price:
                                          '${photographerController.photographerProfile.value.bookingItems!.first.price!.split(" ").first} ${photographerController.photographerProfile.value!.minPrice!}',
                                      totalRating: photographerController
                                          .photographerProfile
                                          .value
                                          .totalRating!,
                                      totalReview: photographerController
                                          .photographerProfile
                                          .value
                                          .totalReviews!),
                              ],
                            )),
                  CreateReusedWidget.errorSuccess(),
                  Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          CreateWebReusedWidget.datePickerWeb(context),
                          const SizedBox(
                            width: 30,
                          ),
                          CreateWebReusedWidget.timePickerWidget(
                              context,
                              photographerController
                                  .photographerProfile.value.busyHours,
                              true),
                        ],
                      )),
                  Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          CreateWebReusedWidget.packagedropdown(
                              photographerController
                                  .photographerProfile.value.bookingItems!),
                          const SizedBox(
                            width: 30,
                          ),
                          CreateWebReusedWidget.locationWidget(
                              context,
                              () => CreateBookingWidgets().onLocationTapWeb(
                                  context: context,
                                  myLocation:
                                      createBookingController.myLocation.value,
                                  isMapDragged:
                                      createBookingController.location.value ==
                                              ""
                                          ? true
                                          : false,
                                  location:
                                      createBookingController.location.value,
                                  onLocationSelected: (value, _myLocation) {
                                    String lat =
                                        _myLocation.latitude.toString();
                                    String lng =
                                        _myLocation.longitude.toString();
                                    createBookingController.location.value =
                                        value;
                                    createBookingController.myLocation.value =
                                        LatLng(
                                            double.parse(lat.length > 9
                                                ? lat.substring(0, 9)
                                                : lat),
                                            double.parse(lng.length > 9
                                                ? lng.substring(0, 9)
                                                : lng));
                                  })),
                        ],
                      )),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: CreateWebReusedWidget.bookingDescriptionWidget(
                      context,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: CreateWebReusedWidget.paymentMethod(),
                  ),
                  Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      width: MediaQuery.of(context).size.width * 0.27,
                      child: WebbuttonCustom(
                          color: ColorConsts.kHeadingsAndLogosColor,
                          title: 'Request a Booking',
                          onPressed: () {
                            yourScrollController.animateTo(
                              0.0,
                              duration: const Duration(seconds: 1),
                              curve: Curves.easeInOut,
                            );

                            createBookingController.createPhotoshoot(
                                context, true);
                          },
                          context: context)),
                  photographerController.loading.value == true
                      ? loadingShimmer()
                      : CreateWebReusedWidget.PriceWidget(),
                  const SizedBox(
                    height: 70,
                  ),
                ],
              )));
  }

  Widget loadingShimmer() {
    return SizedBox();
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

  Widget app(context) {
    return Scaffold(
        resizeToAvoidBottomInset:
            js.WebFunctions().isAndroidBrowser() ? false : true,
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
                        CreateReusedWidget.header(
                            isWeb: false,
                            profilePhoto: photographerController
                                .photographerProfile.value.profilePhoto,
                            name:
                                '${photographerController.photographerProfile.value.firstName ?? ''} ${photographerController.photographerProfile.value.lastName ?? ''}'),
                        CreateReusedWidget.divider(),
                        CreateReusedWidget.ratingAndPrice(
                            price: photographerController
                                .photographerProfile.value.minPrice!,
                            totalRating: photographerController
                                .photographerProfile.value.totalRating!,
                            totalReview: photographerController
                                .photographerProfile.value.totalReviews!),
                        CreateReusedWidget.errorSuccess(),
                        CreateReusedWidget.dateTimePackageForm(context,
                            photographerController.photographerProfile.value),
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
                                title: 'Request a Booking',
                                onPressed: () {
                                  yourScrollController.animateTo(
                                    0.0,
                                    duration: const Duration(seconds: 1),
                                    curve: Curves.easeInOut,
                                  );
                                  createBookingController.createPhotoshoot(
                                      context, false);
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
