import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:go_router/go_router.dart';
import 'package:qap/screens/user-profile/widgets/album_grid.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/icons.dart';
import 'package:qap/Utils/consts/routes.dart';
import 'package:qap/Utils/functions/encryption.dart';
import 'package:qap/screens/settings/profile/screens/visited_locations_screen.dart';
import 'package:qap/screens/user-profile/settings-drawer.dart';
import 'package:qap/screens/settings/profile/controller/profile-controller.dart';
import 'package:qap/screens/settings/profile/controller/user-profile-controller.dart';
import 'package:share_plus/share_plus.dart';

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
                padding: EdgeInsets.only(right: 8),
                child: IconButton(
                  onPressed: _shareProfile,
                  icon: Icon(
                    Icons.share,
                    color: ColorConsts.kBodyTextColor,
                  ),
                ),
              ),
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
                                      Container(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.50,
                                          padding:
                                              EdgeInsets.symmetric(vertical: 2),
                                          child: Text(
                                            profileController
                                                    .profile.value.about ??
                                                "",
                                            maxLines: 2,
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
                      const Tab(
                        icon: Icon(Icons.map, size: 22),
                      ),
                      Tab(
                        icon: SvgPicture.asset(
                          AppIcons.mapUploadsIcon,
                          height: 24,
                          width: 22,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Obx(() => Expanded(
                      child: TabBarView(
                        physics: NeverScrollableScrollPhysics(),
                        children: [
                          VisitedLocationsScreen(),
                          AlbumGrid(
                              showUploadButton: true,
                              submissionList: userProfileController
                                      .myUploads.value.results ??
                                  []),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ));
  }

  Future<void> _shareProfile() async {
    try {
      // Generate the profile URL
      final baseUrl = kIsWeb ? Uri.base.origin : 'https://qap.qa';
      final profileUrl = '$baseUrl/${AppRoutes.userProfileRoute}';

      final box = context.findRenderObject() as RenderBox?;

      final result = await Share.shareUri(
        Uri.parse(profileUrl),
        sharePositionOrigin:
            box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      );

      if (result.status == ShareResultStatus.success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile link shared successfully'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share profile: $e'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }
}
