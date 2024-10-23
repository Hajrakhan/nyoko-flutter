import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/review-section-web.dart';
import 'package:nyoko/homescreen/widgets/package_slider_web.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/about-section.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/rating-widget.dart';
import 'package:transparent_image/transparent_image.dart';

class ProfileShowWeb extends StatelessWidget {
  ProfileShowWeb({
    super.key,
  });
  ProfileController profileController = Get.find();
  final yourScrollController = ScrollController();

  Widget build(BuildContext context) {
    return RawScrollbar(
        thumbColor: ColorConsts.kCardsColor,
        radius: Radius.circular(20),
        thumbVisibility: true,
        controller: yourScrollController,
        thickness: 10,
        trackVisibility: true,
        child: SingleChildScrollView(
            controller: yourScrollController,
            child: ProfileController().isVerifiedPhotographer == true
                ? photographerProfile(context)
                : userProfile(context)));
  }

  Widget photographerProfile(context) {
    double width2 = MediaQuery.of(context).size.width * 0.38;

    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: width2,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        profileWidget(
                            rating:
                                '${profileController.photographerProfile.value.totalRating!.toStringAsFixed(1)} (${profileController.photographerProfile.value.totalReviews})',
                            context: context),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (profileController.photographerProfile.value
                                .bookingItems!.isNotEmpty)
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.38,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ProfileHeading.web("Packages"),
                                    PackagesSliderWeb(
                                        width1:
                                            MediaQuery.of(context).size.width *
                                                0.38,
                                        photographerFullProfile:
                                            profileController
                                                .photographerProfile.value),
                                  ],
                                ),
                              ),
                            const SizedBox(
                              height: 20,
                            ),
                            SizedBox(
                                width: width2,
                                child: ReviewSectionWeb(
                                    photographerProfile: profileController
                                        .photographerProfile.value)),
                            const SizedBox(
                              height: 20,
                            )
                          ],
                        )
                      ]),
                ),
                Container(
                  width: width2,
                  child: Column(
                    children: [
                      Container(
                        width: width2,
                        height: MediaQuery.of(context).size.height * 0.6,
                        child: ClipRRect(
                          child: CachedNetworkImage(
                            imageUrl:
                                profileController.profile.value.coverImage!,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      itemGrid(width2),
                    ],
                  ),
                ),
              ],
            )
          ],
        ));
  }

  Widget userProfile(context) {
    double width2 = MediaQuery.of(context).size.width * 0.38;
    ProfileController profileController = Get.find();
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
        Center(
          child: Container(
            height: 300,
            padding: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(AlignmentConstants.borderRadius),
            ),
            child: ClipRRect(
              borderRadius:
                  BorderRadius.circular(AlignmentConstants.borderRadius),
              child: FadeInImage.memoryNetwork(
                placeholder: kTransparentImage,
                image: profileController.profile!.value.coverImage == ""
                    ? 'https://via.placeholder.com/150'
                    : profileController.profile.value.coverImage!,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            profileWidget(
                context: context,
                rating:
                    "${profileController.photographerProfile.value.totalRatingAsUser} (${profileController.photographerProfile.value.totalReviewsAsUser})"),
            Container(
                width: width2,
                child: ReviewSectionWeb(
                    photographerProfile:
                        profileController.photographerProfile.value)),
          ],
        )
      ],
    );
  }

  Widget profileWidget({int? totalReviews, String? rating, context}) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.38,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(right: 25),
              height: 150,
              width: 150,
              child: ClipRRect(
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
                child: CachedNetworkImage(
                  imageUrl: profileController.profile.value.profileImage == ""
                      ? 'https://via.placeholder.com/150'
                      : profileController.profile.value.profileImage!,
                  fit: BoxFit.cover,
                  height: 150,
                  width: 150,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                      '${profileController.profile.value.firstName} ${profileController.profile.value.lastName}',
                      style: WebStyles.h3Bold()),
                ),
                if (profileController.photographerProfile.value.homeLocation !=
                    null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 10),
                    child: Text(profileController.profile.value.homeLocation!,
                        style: WebStyles.h4()),
                  ),
                RatingWidgets.web(rating: rating)
              ],
            )
          ],
        ),
        if (profileController.photographerProfile.value.about != null)
          ProfileHeading.web("About"),
        if (profileController.photographerProfile.value.about != null)
          Padding(
            padding: const EdgeInsets.only(
              bottom: 20,
            ),
            child: Text(
              profileController.photographerProfile.value.about ?? "",
              style: WebStyles.h7(),
            ),
          ),
      ]),
    );
  }

  Widget itemGrid(double width) {
    int count =
        profileController.photographerProfile.value.portfolioImages!.length;
    const int itemsPerRow = 2;
    const double ratio = 1 / 1;
    const double horizontalPadding = 0;
    final double calcHeight = ((width / itemsPerRow) - (horizontalPadding)) *
        (count / itemsPerRow).ceil() *
        (1 / ratio);
    return SizedBox(
      width: width,
      height: calcHeight,
      child: GridView.builder(
        itemCount: count,
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            mainAxisSpacing: 15,
            crossAxisSpacing: 15,
            crossAxisCount: itemsPerRow,
            childAspectRatio: ratio),
        itemBuilder: (context, index) {
          return Container(
              height: 200,
              width: 200,
              child: ClipRRect(
                child: CachedNetworkImage(
                    imageUrl: profileController.photographerProfile.value
                        .portfolioImages![index].file!,
                    fit: BoxFit.cover),
              ));
        },
      ),
    );
  }
}
