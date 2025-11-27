import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:qpc/Utils/consts/app_styles.dart';
import 'package:qpc/Utils/consts/color_consts.dart';
import 'package:qpc/Utils/consts/icons.dart';
import 'package:qpc/Utils/consts/routes.dart';
import 'package:qpc/Utils/functions/encryption.dart';
import 'package:qpc/not-used-screen/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:qpc/models/my-submissions.dart';
import 'package:qpc/models/portfolio-images.dart';
import 'package:qpc/screens/settings/profile/screens/visited_locations_screen.dart';
import 'package:qpc/screens/user-profile/settings-drawer.dart';
import 'package:qpc/screens/settings/profile/controller/profile-controller.dart';
import 'package:qpc/screens/settings/profile/controller/user-profile-controller.dart';

import 'package:qpc/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:qpc/Utils/functions/random.dart' as js;

// Mock album model
class Album {
  final int id;
  final String title;
  final String date;
  final String image;
  final String photographer;

  Album(
      {required this.id,
      required this.title,
      required this.date,
      required this.image,
      required this.photographer});
}

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  ProfileController profileController = ProfileController();
  UserProfileController userProfileController =
      Get.put(UserProfileController());

  @override
  void initState() {
    // TODO: implement initState
    profileController.getProfile();
    userProfileController.getMapUploads();
    // userProfileController.getMyShoots();
    // userProfileController.getSharedWithMe();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: SizedBox(
              width: 80,
              child: Image.asset(
                AppIcons.appLogo,
                fit: BoxFit.contain,
              ),
            ),
            centerTitle: false,
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              Padding(
                  padding: EdgeInsets.only(right: 20),
                  child: Builder(
                    builder: (context) => IconButton(
                      onPressed: () {
                        Scaffold.of(context).openEndDrawer();
                      },
                      icon: Icon(
                        Icons.menu,
                        color: ColorConsts.kBodyTextColor,
                      ),
                    ),
                  ))
            ],
          ),
          endDrawer: buildDrawer(context),
          backgroundColor: Colors.black,
          body: Padding(
            padding: const EdgeInsets.only(top: 10, left: 12, right: 12),
            child: Column(
              children: [
                Obx(() => profileController.isProfileLoadin.value == false
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                InkWell(
                                    onTap: () {
                                      GoRouter.of(context).go(
                                          '/${AppRoutes.userProfileRoute}/${AppRoutes.sendinviteScreen}');
                                    },
                                    child: CircleAvatar(
                                      radius: 30,
                                      backgroundImage: profileController.profile
                                                      .value.profileImage !=
                                                  null &&
                                              profileController.profile.value
                                                      .profileImage !=
                                                  ""
                                          ? NetworkImage(profileController
                                              .profile.value.profileImage!)
                                          : null,
                                      backgroundColor: Colors.grey[800],
                                      child: (profileController.profile.value
                                                      .profileImage ==
                                                  null ||
                                              profileController.profile.value
                                                      .profileImage ==
                                                  "")
                                          ? const Icon(Icons.person,
                                              color: Colors.white)
                                          : null, // optional for placeholder background
                                    )),
                                const SizedBox(width: 12),
                                Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "${profileController.profile.value.firstName ?? ""} ${profileController.profile.value.lastName ?? ""}"
                                          .capitalize!,
                                      style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white),
                                    ),
                                    if (profileController.profile.value.about !=
                                        "")
                                      Padding(
                                          padding:
                                              EdgeInsets.symmetric(vertical: 2),
                                          child: Text(
                                            profileController
                                                    .profile.value.about ??
                                                "",
                                            maxLines: 1,
                                            style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 11),
                                          )),
                                  ],
                                ),
                              ],
                            ),
                            InkWell(
                              onTap: () {
                                profileController.initializeController();
                                GoRouter.of(context).go(
                                    "/${AppRoutes.userProfileRoute}/${AppRoutes.profileScreen}/${encodeBookingId("1")}");
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(7),
                                  border: Border.all(
                                      color: ColorConsts.kBodyTextColor
                                          .withOpacity(0.6),
                                      width: 1),
                                ),
                                child: const Text(
                                  "Edit Profile",
                                ),
                              ),
                            )
                          ])
                    : SizedBox()),
                const SizedBox(height: 15),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TabBar(
                    indicatorColor: Colors.white,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white54,
                    tabs: [
                      Tab(
                        icon: SvgPicture.asset(
                          AppIcons.mapUploadsIcon,
                          height: 24,
                          width: 22,
                        ),
                      ),
                      Tab(
                        icon: Icon(Icons.map, size: 22),
                      ),
                      // Tab(
                      //   icon: SvgPicture.asset(
                      //     AppIcons.shareWithMeIcon,
                      //     height: 22,
                      //     width: 22,
                      //   ),
                      // ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Obx(() => Expanded(
                      child: TabBarView(
                        children: [
                          AlbumGrid(
                              submissionList: userProfileController
                                      .myUploads.value.results ??
                                  []),
                          VisitedLocationsScreen(),
                          // AlbumGrid1(
                          //     albums: userProfileController
                          //             .sharedWithMe.value.results ??
                          //         []),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ));
  }
}

class AlbumGrid extends StatelessWidget {
  final List<MySubmissionList> submissionList;
  const AlbumGrid({super.key, required this.submissionList});

  @override
  Widget build(BuildContext context) {
    if (submissionList.isEmpty) {
      return _buildUploadButton(
        context,
        () {
          GoRouter.of(context)
              .go('/${AppRoutes.userProfileRoute}/${AppRoutes.addPhotoScreen}');
        },
        "Supported formats: JPG, PNG, WebP",
      );
    }

    return MasonryGridView.builder(
      shrinkWrap: true,
      gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // Number of columns
      ),
      itemCount: submissionList.length + 1,
      mainAxisSpacing: 10, // Vertical spacing
      crossAxisSpacing: 10, // Horizontal spacing
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildUploadButton(
            context,
            () {
              GoRouter.of(context).go(
                  '/${AppRoutes.userProfileRoute}/${AppRoutes.addPhotoScreen}');
            },
            "Supported formats: JPG, PNG, WebP",
          );
        }
        final album = submissionList[index - 1];

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => PhotographerPortfolioImageView(
                      currentIndex: index,
                      images: submissionList
                          .map((e) => PortfolioImage(file: e.file.file))
                          .toList(),
                    )));
          },
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: album.file!.file == null
                ? Icon(Icons.broken_image)
                : CachedNetworkImage(
                    imageUrl: album.file.file,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorWidget: (context, error, stackTrace) {
                      return const Icon(Icons.broken_image);
                    },
                  ),
          ),
        );
      },
    );
  }
}

Widget _buildUploadButton(context, Function()? onTap, String t2,
    {Widget widget = const SizedBox()}) {
  return GestureDetector(
    onTap: () => onTap!(),
    child: Container(
      width: double.infinity,
      height: 150,
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: ColorConsts.kBodyTextColor),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(
              Icons.add,
              color: ColorConsts.kBodyTextColor,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            t2,
            style: AppStyles.h10(color: Colors.white, letterSpacing: 0.0),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          widget
        ],
      ),
    ),
  );
}
