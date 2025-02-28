import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/models/portfolio-images.dart';
import 'package:nyoko/packages/widgets/packageslider.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/about-section.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/rating-widget.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/reviewSection-app.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:transparent_image/transparent_image.dart';

import '../../../homescreen/photogrpaher.dart/reviews/screens/reviews_screen.dart';

class ProfileShow extends StatelessWidget {
  ProfileShow({
    super.key,
  });
  ProfileController profileController = Get.find();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        child: AuthController().isVerifiedPhotographer == true
            ? photographerProfile(context)
            : userProfile(context));
  }

  Widget photographerProfile(context) {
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
            profileController.isLoading.value == true
                ? Container(
                    height: 200,
                  )
                : profileController.portflio.isNotEmpty
                    ? PortfolioScroll(
                        portflio: profileController.portflio,
                      )
                    : profileController.profile.value.coverImage == "" ||
                            profileController.profile.value.coverImage == null
                        ? defaultCoverImage(height: 200)
                        : Container(
                            height: 200,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                  AlignmentConstants.borderRadius),
                              image: DecorationImage(
                                image: CachedNetworkImageProvider(
                                  profileController.profile.value.coverImage!,
                                ),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
            const SizedBox(height: 30),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              profileWidget(
                context: context,
                rating: profileController.photographerProfile.value.totalRating!
                    .toStringAsFixed(1),
                totalReviews:
                    profileController.photographerProfile.value.totalReviews,
                imageUrl: profileController.profile.value.profileImage!,
                name:
                    '${profileController.profile.value.firstName} ${profileController.profile.value.lastName}',
                location: profileController.profile.value.homeLocation,
              ),
              ProfileWidgets.about(profileController.profile.value.about),
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //if you are a photographer
                  AuthController().isVerifiedPhotographer
                      ? ProfileHeading.app('Packages')
                      : const SizedBox(),

                  profileController
                          .photographerProfile.value.bookingItems!.isNotEmpty
                      ? PackagesSlider(
                          photoshootDetailId: null,
                          chatId: 0,
                          photographerFullProfile:
                              profileController.photographerProfile.value)
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text("You don't have any packages",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: ColorConsts.kBodyTextColor,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w400,
                                    fontSize: 12)),
                          ],
                        ),
                  const SizedBox(
                    height: 20,
                  ),
                ],
              )
            ]),
          ],
        ));
  }

  Widget userProfile(context) {
    ProfileController profileController = Get.find();
    return Obx(() => Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 10,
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
                height: 230,
                padding: const EdgeInsets.only(top: 10, bottom: 20),
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(AlignmentConstants.borderRadius),
                ),
                child: profileController.profile.value.coverImage == "" ||
                        profileController.profile.value.coverImage == null
                    ? defaultCoverImage(height: 200)
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(
                            AlignmentConstants.borderRadius),
                        child: FadeInImage.memoryNetwork(
                          placeholder: kTransparentImage,
                          image:
                              profileController.profile.value.coverImage == ""
                                  ? 'https://via.placeholder.com/150'
                                  : profileController.profile.value.coverImage!,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              profileWidget(
                context: context,
                rating: profileController
                    .photographerProfile.value.totalRatingAsUser!
                    .toStringAsFixed(1),
                totalReviews: profileController
                    .photographerProfile.value.totalReviewsAsUser,
                location: profileController.profile.value.homeLocation,
                imageUrl: profileController.profile.value.profileImage,
                name:
                    '${profileController.profile.value.firstName} ${profileController.profile.value.lastName}',
              ),
              ProfileWidgets.about(profileController.profile.value.about),
              const SizedBox(
                height: 20,
              ),
            ]),
          ],
        ));
  }

  Widget profileWidget(
      {String? imageUrl,
      String? name,
      String? location,
      int? totalReviews,
      String? rating,
      context}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 100,
          width: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
          ),
          child: imageUrl == null || imageUrl == ''
              ? defaultUserIcon(size: 50)
              : ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: FadeInImage.memoryNetwork(
                    placeholder: kTransparentImage,
                    image: imageUrl == ''
                        ? 'https://via.placeholder.com/150'
                        : imageUrl,
                    fit: BoxFit.cover,
                  )),
        ),
        const SizedBox(width: 20),
        Flexible(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name!.capitalize!,
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 22,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
              location == ""
                  ? const SizedBox()
                  : Padding(
                      padding: const EdgeInsets.only(top: 10.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: ColorConsts.kHeadingsAndLogosColor,
                          ),
                          const SizedBox(width: 5),
                          SizedBox(
                            width: 180,
                            child: Text(
                              location!,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
              const SizedBox(
                height: 10,
              ),
              InkWell(
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => ReviewsScreen(
                                  dataVerified: profileController
                                              .photographerProfile
                                              .value
                                              .dataVerified ==
                                          true &&
                                      profileController.photographerProfile
                                              .value.published ==
                                          true,
                                  ratingAsUser: profileController
                                      .photographerProfile
                                      .value
                                      .totalRatingAsUser,
                                  totalReviewsAsUser: profileController
                                      .photographerProfile
                                      .value
                                      .totalReviewsAsUser,
                                  userId: profileController
                                      .photographerProfile.value.id!
                                      .toString(),
                                  rating: profileController
                                      .photographerProfile.value.totalRating,
                                  totalReviews: profileController
                                      .photographerProfile.value.totalReviews,
                                  selectedTab: 0,
                                )));
                  },
                  child: RatingWidgets.app(
                      rating: rating, totalReviews: totalReviews))
            ],
          ),
        ),
      ],
    );
  }
}

Widget ratingWidget({int? totalReviews, String? rating}) {
  return Row(
    children: [
      const Icon(
        Icons.star_rounded,
        size: 16,
        color: ColorConsts.kPendingButtonColor,
      ),
      const SizedBox(width: 5),
      Text(
        '${double.parse(rating != 'null' ? rating! : '0').toStringAsFixed(1)} (${totalReviews.toString()})',
        style: const TextStyle(
          fontSize: 12,
          fontFamily: kFontFamily,
          color: ColorConsts.kHeadingsAndLogosColor,
          fontWeight: FontWeight.w400,
        ),
      ),
    ],
  );
}

class PortfolioScroll extends StatefulWidget {
  PortfolioScroll({super.key, this.portflio});
  List<PortfolioImage>? portflio;

  @override
  State<PortfolioScroll> createState() => _PortfolioScrollState();
}

class _PortfolioScrollState extends State<PortfolioScroll> {
  int _currentPage = 0;
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          height: 310,
          child: PageView.builder(
            itemCount: widget.portflio!.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index - 1;
              });
            },
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(7.0),
                ),
                child: FadeInImage.memoryNetwork(
                  placeholder: kTransparentImage,
                  image: widget.portflio![_currentPage].file!,
                ),
              );
            },
          ),
        ),
        Positioned(
          left: 0,
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              size: 18,
              color: ColorConsts.kHeadingsAndLogosColor,
            ),
            onPressed: () {
              if (_currentPage > 0) {
                setState(() {
                  _currentPage--;
                });
              }
            },
          ),
        ),
        Positioned(
          right: 0,
          child: IconButton(
            icon: const Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: ColorConsts.kHeadingsAndLogosColor,
            ),
            onPressed: () {
              if (_currentPage < widget.portflio!.length - 1) {
                setState(() {
                  _currentPage++;
                });
              }
            },
          ),
        ),
      ],
    );
  }
}
