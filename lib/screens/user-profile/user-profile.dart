import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/screens/user-profile/settings-drawer.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/controller/user-profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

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

final mockAlbums = [
  Album(
      id: 1,
      title: "Wedding Shoot",
      date: "May 2025",
      image: "assets/album1.jpg",
      photographer: "Ali Studios"),
  Album(
      id: 2,
      title: "Birthday Bash",
      date: "March 2025",
      image: "assets/album2.jpg",
      photographer: "Fatima Clicks"),
  Album(
      id: 3,
      title: "Casual Portraits",
      date: "January 2025",
      image: "assets/album3.jpg",
      photographer: "LensCraft"),
];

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
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
        length: 3,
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
            padding: const EdgeInsets.only(top: 20, left: 12, right: 12),
            child: Column(
              children: [
                Obx(() => profileController.isProfileLoadin.value == false
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundImage:
                                profileController.profile.value.profileImage !=
                                        null
                                    ? NetworkImage(profileController
                                        .profile.value.profileImage!)
                                    : null,
                            backgroundColor: Colors.grey[800],
                            child: (profileController
                                            .profile.value.profileImage ==
                                        null ||
                                    profileController
                                            .profile.value.profileImage ==
                                        "")
                                ? const Icon(Icons.person, color: Colors.white)
                                : null, // optional for placeholder background
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                if (profileController.profile.value.about != "")
                                  Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 2),
                                      child: Text(
                                        profileController.profile.value.about ??
                                            "",
                                        maxLines: 1,
                                        style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 11),
                                      )),
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () {
                                    GoRouter.of(context).go(
                                        "/${AppRoutes.profileScreen}/${encodeBookingId("1")}");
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
                              ],
                            ),
                          ),
                        ],
                      )
                    : SizedBox()),
                const SizedBox(height: 30),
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
                          height: 25,
                          width: 27,
                        ),
                      ),
                      Tab(
                        icon: SvgPicture.asset(
                          AppIcons.myShootsIcon,
                          height: 25,
                          width: 27,
                        ),
                      ),
                      Tab(
                        icon: SvgPicture.asset(
                          AppIcons.shareWithMeIcon,
                          height: 25,
                          width: 27,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Expanded(
                //   child: TabBarView(
                //     children: [
                //       AlbumGrid(albums: mockAlbums),
                //       AlbumGrid(albums: mockAlbums.sublist(0, 2)),
                //       AlbumGrid(albums: mockAlbums.sublist(1)),
                //     ],
                //   ),
                // ),
              ],
            ),
          ),
        ));
  }
}

class AlbumGrid extends StatelessWidget {
  final List<Album> albums;
  const AlbumGrid({super.key, required this.albums});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.only(top: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1, // Can make responsive
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.3,
      ),
      itemCount: albums.length,
      itemBuilder: (context, index) {
        final album = albums[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 3)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.asset(album.image,
                    fit: BoxFit.cover, height: 120, width: double.infinity),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(album.title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14)),
                    const SizedBox(height: 2),
                    Text("by ${album.photographer}",
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white54)),
                    const SizedBox(height: 2),
                    Text(album.date,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white54)),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () {},
                      child: const Text("View Album",
                          style: TextStyle(
                              fontSize: 12, color: Colors.blueAccent)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
