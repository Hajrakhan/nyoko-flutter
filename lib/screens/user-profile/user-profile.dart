import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/screens/external-linkk-screen.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/not-used-screen/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:nyoko/models/my-shoots.dart';
import 'package:nyoko/models/my-submissions.dart';
import 'package:nyoko/models/portfolio-images.dart';
import 'package:nyoko/screens/user-profile/settings-drawer.dart';
import 'package:nyoko/screens/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/screens/settings/profile/controller/user-profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

import 'package:nyoko/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/random.dart' as js;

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
    userProfileController.getMyShoots();
    userProfileController.getSharedWithMe();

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
                          InkWell(
                              onTap: () {
                                GoRouter.of(context).go(
                                    '/${AppRoutes.userProfileRoute}/${AppRoutes.sendinviteScreen}');
                              },
                              child: CircleAvatar(
                                radius: 40,
                                backgroundImage: profileController
                                            .profile.value.profileImage !=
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
                                    ? const Icon(Icons.person,
                                        color: Colors.white)
                                    : null, // optional for placeholder background
                              )),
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
                          height: 24,
                          width: 22,
                        ),
                      ),
                      Tab(
                        icon: SvgPicture.asset(AppIcons.myShootsIcon,
                            height: 22, width: 22),
                      ),
                      Tab(
                        icon: SvgPicture.asset(
                          AppIcons.shareWithMeIcon,
                          height: 22,
                          width: 22,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Obx(() => Expanded(
                      child: TabBarView(
                        children: [
                          AlbumGrid(
                              submissionList: userProfileController
                                      .mapUploads.value.results ??
                                  []),
                          AlbumGrid1(
                              albums: userProfileController
                                      .myShoots.value.results ??
                                  []),
                          AlbumGrid1(
                              albums: userProfileController
                                      .sharedWithMe.value.results ??
                                  []),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ));
  }
}

class AlbumGrid1 extends StatelessWidget {
  final List<MyShoots> albums;
  const AlbumGrid1({super.key, required this.albums});

  @override
  Widget build(BuildContext context) {
    if (albums.isEmpty) {
      return const Center(child: Text("No albums found"));
    }
    return ListView.builder(
        itemCount: albums.length,
        itemBuilder: (context, item) {
          int? bookingId;
          DateTime? bookingDate;
          if (albums[item].booking != null) {
            bookingId = albums[item].booking!.id!;
            bookingDate = albums[item].bookingDate!;
          } else if (albums[item].deliverable != null) {
            bookingId = albums[item].deliverable!.id!;
            bookingDate = albums[item].dateCreated!;
          }

          return InkWell(
              onTap: () {
                // GoRouter.of(context).go(
                //     '/${AppRoutes.userProfileRoute}/${AppRoutes.viewImageScreen}/${bookingId!}');
                if (kIsWeb) {
                  try {
                    js.WebFunctions().open(albums[item].externalLink!);
                  } catch (e) {
                    showSnackBar(ValidationErrors.invalidUrl, false, context);
                  }
                } else {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) =>
                          ExternalLinkScreen(albums[item].externalLink!)));
                }
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                margin: EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: ColorConsts.kCardsColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: ColorConsts.kCardsColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.file_copy_rounded,
                          color: ColorConsts.kBodyTextColor),
                    ),
                    SizedBox(width: 10),
                    Text(
                        "${bookingDate!.day} ${monthNameShort(bookingDate.month)} ${bookingDate.year}")
                  ],
                ),
              ));
        });
  }
}

class AlbumGrid3 extends StatelessWidget {
  final List<Album> albums;
  const AlbumGrid3({super.key, required this.albums});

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

class AlbumGrid extends StatelessWidget {
  final List<MySubmissionList> submissionList;
  const AlbumGrid({super.key, required this.submissionList});

  @override
  Widget build(BuildContext context) {
    if (submissionList.isEmpty) {
      return _buildUploadButton(context);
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
          return _buildUploadButton(context);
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

  Widget _buildUploadButton(context) {
    return GestureDetector(
      onTap: () {
        GoRouter.of(context).go('/${AppRoutes.addPhotoScreen}');
      },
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
              "Supported formats: JPG, PNG, WebP",
              style: AppStyles.h10(color: Colors.white, letterSpacing: 0.0),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
