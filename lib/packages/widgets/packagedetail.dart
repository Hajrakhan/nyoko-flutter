import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/screens/create-booking-screen.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:photo_view/photo_view.dart';

class PackageDetails extends StatelessWidget {
  PhotographerFullProfile? photographerFullProfile;

  int? index;
  PackageDetails({super.key, this.photographerFullProfile, this.index});
  int? currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Container(
          decoration: const BoxDecoration(
            color: ColorConsts.kBackgroundColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          width: MediaQuery.of(context).size.width,
          child: Stack(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //cover image
                  GestureDetector(
                    onTap: () {
                      //show image in full screen using hero animation in a dialog
                      showDialog(
                          context: context,
                          barrierColor: ColorConsts.kBackgroundColor,
                          builder: (BuildContext context) {
                            return Dialog(
                              elevation: 50,
                              backgroundColor: Colors.transparent,
                              child: SafeArea(
                                child: Stack(
                                  children: [
                                    Container(
                                      width: MediaQuery.of(context).size.width,
                                      decoration: BoxDecoration(
                                        color: Colors.transparent,
                                        shape: BoxShape.rectangle,
                                        borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(10),
                                            topRight: Radius.circular(10)),
                                        image: DecorationImage(
                                          image: NetworkImage(
                                              photographerFullProfile!
                                                      .bookingItems![index!]
                                                      .coverImage ??
                                                  ''),
                                          fit: BoxFit.fitWidth,
                                          onError: (exception, stackTrace) {
                                            //retr
                                          },
                                          opacity: 0.9,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 10,
                                      right: 10,
                                      child: IconButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                        },
                                        icon: const Icon(
                                          Icons.close,
                                          color: ColorConsts.kBodyTextColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          });
                    },
                    child: Container(
                      height: 280,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        shape: BoxShape.rectangle,
                        borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(10),
                            topRight: Radius.circular(10)),
                        image: DecorationImage(
                          image: NetworkImage(photographerFullProfile!
                                  .bookingItems![index!].coverImage ??
                              ''),
                          fit: BoxFit.cover,
                          onError: (exception, stackTrace) {
                            //retr
                          },
                          opacity: 0.9,
                        ),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.only(
                        left: 20, right: 20, top: 30, bottom: 10),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              photographerFullProfile!
                                      .bookingItems![index!].name ??
                                  '',
                              style: AppStyles.headingSemiBold()),
                          if (photographerFullProfile!.bookingItems![index!]
                              .portfolioImages!.isNotEmpty)
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(
                                    height: 30,
                                  ),
                                  Text('Portfolio Images',
                                      style: AppStyles.mediumSemiBoldBody()),
                                  const SizedBox(
                                      height:
                                          AlignmentConstants.spaceBetweenCards +
                                              10),
                                  SizedBox(
                                    height: 110,
                                    child: ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: photographerFullProfile!
                                          .bookingItems![index!]
                                          .portfolioImages!
                                          .length,
                                      itemBuilder: (context, index1) {
                                        return GestureDetector(
                                          onTap: () {
                                            currentIndex = index1;
                                            _showImagePreview(
                                              context,
                                            );
                                          },
                                          child: Container(
                                            width: 120,
                                            margin: const EdgeInsets.only(
                                                right: 10),
                                            height: 115,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      AlignmentConstants
                                                          .borderRadius),
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      AlignmentConstants
                                                          .borderRadius),
                                              child: CachedNetworkImage(
                                                imageUrl:
                                                    photographerFullProfile!
                                                        .bookingItems![index!]!
                                                        .portfolioImages![
                                                            index1]
                                                        .file,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  )
                                ]),
                          const SizedBox(
                            height: 30,
                          ),
                          Text('Package Details',
                              style: AppStyles.mediumSemiBoldBody()),
                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),
                          Text(
                              photographerFullProfile!
                                      .bookingItems![index!].description ??
                                  "",
                              style: AppStyles.mediumBody()),
                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),
                          Text('Category',
                              style: AppStyles.mediumSemiBoldBody()),
                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),
                          Text(
                              photographerFullProfile!.bookingItems![index!]
                                      .catagoryId!.name! ??
                                  "",
                              style: AppStyles.mediumBody()),
                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),
                          Text('Price', style: AppStyles.mediumSemiBoldBody()),
                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),
                          Text(
                              photographerFullProfile!
                                      .bookingItems![index!].price ??
                                  "",
                              style: AppStyles.mediumBody()),
                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),
                          Text('Duration',
                              style: AppStyles.mediumSemiBoldBody()),
                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),
                          Text(
                              "${photographerFullProfile!.bookingItems![index!].time} Hours" ??
                                  "",
                              style: AppStyles.mediumBody()),
                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),
                          if (!ProfileController()
                              .isMe(photographerFullProfile!.id!))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: requestABookingButton(
                                  photographerFullProfile!, context)!,
                            ),
                        ]),
                  ),
                ],
              ),

              //close button
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.close,
                    color: ColorConsts.kBodyTextColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showImagePreview(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.only(bottom: 69),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Stack(
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    color: ColorConsts.kBackgroundColor,
                    padding: const EdgeInsets.only(bottom: 60),
                    height: MediaQuery.of(context).size.height * 0.9,
                    child: PageView.builder(
                      itemCount: photographerFullProfile!
                          .bookingItems![index!].portfolioImages!.length,
                      onPageChanged: (index) {
                        setState(() {
                          currentIndex = index;
                        });
                      },
                      itemBuilder: (context, index1) {
                        return PhotoView(
                          imageProvider: CachedNetworkImageProvider(
                              photographerFullProfile!.bookingItems![index!]
                                  .portfolioImages![currentIndex!].file),
                          minScale: PhotoViewComputedScale.contained * 0.9,
                          maxScale: PhotoViewComputedScale.covered * 2,
                          enableRotation: true,
                        );
                      },
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.1,
                        child: const CircleAvatar(
                          backgroundColor: Color(0xff3A3B3B),
                          child: ClipOval(
                            child: Icon(Icons.close,
                                color: ColorConsts.kHeadingsAndLogosColor),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  requestABookingButton(PhotographerFullProfile snapshot, context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: TextButton(
        onPressed: () {
          FirebaseAnalytics.instance.logEvent(
              name: 'RequestBooking',
              parameters: {'photographerId': snapshot.id ?? 0});
          Get.delete<CreateBookingController>();
          CreateBookingController createBookingControlelr =
              Get.put(CreateBookingController());
          createBookingControlelr.selectedPkg!.value =
              photographerFullProfile!.bookingItems![index!];
          PersistentNavBarNavigator.pushNewScreen(context,
              screen: CreateBookingScreen(profile: snapshot));
        },
        style: ButtonStyle(
          backgroundColor:
              MaterialStateProperty.all(ColorConsts.kHeadingsAndLogosColor),
          shape: MaterialStateProperty.all<RoundedRectangleBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(7),
            ),
          ),
          padding: MaterialStateProperty.all(
            const EdgeInsets.symmetric(vertical: 13, horizontal: 40),
          ),
        ),
        child: const Text(
          'Request a Booking',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
