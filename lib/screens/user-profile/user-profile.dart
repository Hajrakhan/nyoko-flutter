import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:go_router/go_router.dart';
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

class AlbumGrid extends StatefulWidget {
  final List<MySubmissionList> submissionList;
  const AlbumGrid({super.key, required this.submissionList});

  @override
  State<AlbumGrid> createState() => _AlbumGridState();
}

class _AlbumGridState extends State<AlbumGrid> {
  bool isUploading = false;
  final UserProfileController userProfileController =
      Get.find<UserProfileController>();

  Widget _buildVideoThumbnail(
      BuildContext context, MySubmissionList submission) {
    return GestureDetector(
        onTap: () {
          _showVideoPlayer(context, submission);
        },
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          child: Container(
            height: 150,
            decoration: BoxDecoration(
              image: DecorationImage(
                image:
                    CachedNetworkImageProvider(submission.thumbnailUrl ?? ""),
                fit: BoxFit.cover,
              ),
            ),
            width: 150,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Thumbnail or placeholder
                // Container(
                //   color: Colors.grey[900],
                //   child: const Icon(Icons.videocam,
                //       color: Colors.white70, size: 40),
                // ),
                // Play button overlay
                Container(
                  color: Colors.black26,
                  child: const Center(
                    child: Icon(
                      Icons.play_circle_filled,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                ),
                // Video indicator badge
                Positioned(
                  top: 4,
                  left: 4,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.videocam, color: Colors.white, size: 12),
                        SizedBox(width: 4),
                        Text(
                          "VIDEO",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  void _showVideoPlayer(BuildContext context, MySubmissionList submission) {
    if (submission.videoUrl == null || submission.videoUrl!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Video URL not available"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _VideoPlayerScreen(
          videoUrl: submission.videoUrl!,
          title: submission.locationName ?? "Video",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.submissionList.isEmpty) {
      return _buildUploadButton(
        context,
        () {
          GoRouter.of(context)
              .go('/${AppRoutes.userProfileRoute}/${AppRoutes.addPhotoScreen}');
        },
        "Supported formats: JPG, PNG, WebP, MP4, MOV",
        isUploading: isUploading,
      );
    }

    return MasonryGridView.builder(
      shrinkWrap: true,
      gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // Number of columns
      ),
      itemCount: widget.submissionList.length + 1,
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
            "Supported formats: JPG, PNG, WebP, MP4, MOV",
            isUploading: isUploading,
          );
        }
        final album = widget.submissionList[index - 1];

        // Check if this is a video based on type field
        final isVideo = album.type != null &&
            album.type!.toLowerCase() == 'video' &&
            (album.videoUrl != null && album.videoUrl!.isNotEmpty);

        if (isVideo) {
          return _buildVideoThumbnail(context, album);
        } else {
          // It's an image
          return GestureDetector(
            onTap: () {
              // Filter only images for the portfolio viewer
              final images = widget.submissionList
                  .where(
                      (e) => e.type == null || e.type!.toLowerCase() != 'video')
                  .map((e) => PortfolioImage(file: e.file.file))
                  .toList();

              final imageIndex = widget.submissionList
                  .where(
                      (e) => e.type == null || e.type!.toLowerCase() != 'video')
                  .toList()
                  .indexOf(album);

              Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => PhotographerPortfolioImageView(
                        currentIndex: imageIndex >= 0 ? imageIndex + 1 : 1,
                        images: images,
                      )));
            },
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              child: album.file.file.isEmpty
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
        }
      },
    );
  }
}

Widget _buildUploadButton(context, Function()? onTap, String t2,
    {Widget widget = const SizedBox(), bool isUploading = false}) {
  return GestureDetector(
    onTap: isUploading ? null : () => onTap!(),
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
            child: isUploading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Icon(
                    Icons.add,
                    color: ColorConsts.kBodyTextColor,
                    size: 24,
                  ),
          ),
          const SizedBox(height: 12),
          Text(
            isUploading ? "Uploading..." : t2,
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

// Video Player Screen
class _VideoPlayerScreen extends StatefulWidget {
  final String videoUrl;
  final String title;

  const _VideoPlayerScreen({
    required this.videoUrl,
    required this.title,
  });

  @override
  State<_VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<_VideoPlayerScreen> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      // For S3 signed URLs, we don't need Authorization headers
      // The signature is already in the URL query parameters
      // Check if it's an S3 URL or a stream endpoint
      final isS3Url = widget.videoUrl.contains('s3.') ||
          widget.videoUrl.contains('amazonaws.com');

      Map<String, String> headers = {};

      // Only add Authorization header if it's NOT an S3 signed URL
      if (!isS3Url) {
        final LocalStorage storage = LocalStorage('nyoko');
        final token = storage.getItem('token');
        if (token != null) {
          headers['Authorization'] = 'Bearer $token';
        }
      }

      print("Initializing video with URL: ${widget.videoUrl}");
      print("Is S3 URL: $isS3Url");

      // Create controller with or without headers
      if (headers.isNotEmpty) {
        _controller = VideoPlayerController.networkUrl(
          Uri.parse(widget.videoUrl),
          httpHeaders: headers,
        );
      } else {
        _controller = VideoPlayerController.networkUrl(
          Uri.parse(widget.videoUrl),
        );
      }

      await _controller!.initialize();

      print("Video initialized successfully");

      setState(() {
        _isInitialized = true;
        _isLoading = false;
        _isPlaying = _controller!.value.isPlaying;
      });

      _controller!.addListener(() {
        if (mounted) {
          setState(() {
            _isPlaying = _controller!.value.isPlaying;
          });
        }
      });
    } catch (e, stackTrace) {
      print("Video initialization error: $e");
      print("Stack trace: $stackTrace");
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load video: ${e.toString()}';
      });
    }
  }

  void _togglePlayPause() {
    if (_controller == null || !_isInitialized) return;

    setState(() {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
      } else {
        _controller!.play();
      }
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.title,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.red, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isLoading = true;
                            _errorMessage = null;
                          });
                          _initializeVideo();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _isInitialized && _controller != null
                  ? Center(
                      child: AspectRatio(
                        aspectRatio: _controller!.value.aspectRatio,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            VideoPlayer(_controller!),
                            GestureDetector(
                              onTap: _togglePlayPause,
                              child: Container(
                                color: Colors.transparent,
                                child: _isPlaying
                                    ? const SizedBox.shrink()
                                    : const Icon(
                                        Icons.play_circle_filled,
                                        color: Colors.white,
                                        size: 80,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
    );
  }
}
