import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:go_router/go_router.dart';
import 'package:qpc/screens/user-profile/widgets/album_grid.dart';
import 'package:video_player/video_player.dart';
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
import 'package:localstorage/localstorage.dart';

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
                    isScrollable: false,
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
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Obx(() => Expanded(
                      child: TabBarView(
                        physics: NeverScrollableScrollPhysics(),
                        children: [
                          AlbumGrid(
                              showUploadButton: true,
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
