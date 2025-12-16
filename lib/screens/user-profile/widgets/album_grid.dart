import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:localstorage/localstorage.dart';
import 'package:qpc/Utils/consts/app_styles.dart';
import 'package:qpc/Utils/consts/color_consts.dart';
import 'package:qpc/Utils/consts/routes.dart';
import 'package:qpc/models/my-submissions.dart';
import 'package:qpc/models/portfolio-images.dart';
import 'package:qpc/not-used-screen/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:qpc/screens/settings/profile/controller/user-profile-controller.dart';
import 'package:video_player/video_player.dart';

class AlbumGrid extends StatefulWidget {
  final List<MySubmissionList> submissionList;
  final bool showUploadButton;
  const AlbumGrid(
      {super.key,
      required this.showUploadButton,
      required this.submissionList});

  @override
  State<AlbumGrid> createState() => _AlbumGridState();
}

class _AlbumGridState extends State<AlbumGrid> {
  bool isUploading = false;
  final UserProfileController userProfileController =
      Get.find<UserProfileController>();

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      final parsed = DateTime.tryParse(dateString);
      if (parsed == null) return '';
      final formatter = DateFormat('d MMM yyyy');
      return formatter.format(parsed);
    } catch (e) {
      return '';
    }
  }

  Widget _buildVideoThumbnail(
      BuildContext context, MySubmissionList submission) {
    final formattedDate = _formatDate(submission.dateCreated);
    return GestureDetector(
        onTap: () {
          _showVideoPlayer(context, submission);
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 12.r,
                offset: Offset(0, 6.h),
              )
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18.r),
            child: Container(
              height: 150.h,
              decoration: BoxDecoration(
                image: submission.thumbnailUrl != null &&
                        submission.thumbnailUrl!.isNotEmpty
                    ? DecorationImage(
                        image: CachedNetworkImageProvider(
                            submission.thumbnailUrl ?? ""),
                        fit: BoxFit.cover,
                      )
                    : null,
                color: submission.thumbnailUrl == null ||
                        submission.thumbnailUrl!.isEmpty
                    ? Colors.grey[850]
                    : null,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Play button overlay
                  Container(
                    color: Colors.black26,
                    child: Center(
                      child: Icon(
                        Icons.play_circle_filled,
                        color: Colors.white,
                        size: 50.sp,
                      ),
                    ),
                  ),
                  // Gradient overlay
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.05),
                            Colors.black.withOpacity(0.7),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                  // Video indicator badge
                  Positioned(
                    top: 12.h,
                    left: 12.w,
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.videocam,
                              color: Colors.white, size: 12.sp),
                          SizedBox(width: 4.w),
                          Text(
                            "VIDEO",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Uploaded date at bottom
                  if (formattedDate.isNotEmpty)
                    Positioned(
                      left: 14.w,
                      right: 14.w,
                      bottom: 14.h,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 11.sp,
                              color: Colors.white70,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              formattedDate,
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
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
      itemCount: widget.showUploadButton
          ? widget.submissionList.length + 1
          : widget.submissionList.length,
      mainAxisSpacing: 10, // Vertical spacing
      crossAxisSpacing: 10, // Horizontal spacing
      itemBuilder: (context, index) {
        final tileHeight = index.isEven ? 230 : 280;
        if (widget.showUploadButton && index == 0) {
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
        final album = widget.showUploadButton
            ? widget.submissionList[index - 1]
            : widget.submissionList[index];

        // Check if this is a video based on type field
        final isVideo = album.type != null &&
            album.type!.toLowerCase() == 'video' &&
            (album.videoUrl != null && album.videoUrl!.isNotEmpty);

        if (isVideo) {
          return _buildVideoThumbnail(context, album);
        } else {
          // It's an image
          final formattedDate = _formatDate(album.dateCreated);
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
                        currentIndex: widget.showUploadButton
                            ? imageIndex >= 0
                                ? imageIndex + 1
                                : 1
                            : imageIndex >= 0
                                ? imageIndex
                                : 1,
                        images: images,
                      )));
            },
            child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.35),
                      blurRadius: 12.r,
                      offset: Offset(0, 6.h),
                    )
                  ],
                ),
                child: ClipRRect(
                    borderRadius: BorderRadius.circular(18.r),
                    child: Container(
                      height: tileHeight.h,
                      child: Stack(children: [
                        Positioned.fill(
                          child: album.file.file.isEmpty
                              ? Container(
                                  color: Colors.grey[850],
                                  child: Icon(
                                    Icons.broken_image_outlined,
                                    color: Colors.white24,
                                    size: 32.sp,
                                  ),
                                )
                              : CachedNetworkImage(
                                  imageUrl: album.file.file,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  placeholder: (context, url) => Container(
                                    color: Colors.grey[850],
                                    alignment: Alignment.center,
                                    child: SizedBox(
                                      width: 20.w,
                                      height: 20.w,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.w,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          Colors.white24,
                                        ),
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, error, stackTrace) {
                                    return Container(
                                      color: Colors.grey[850],
                                      child: Icon(
                                        Icons.broken_image_outlined,
                                        color: Colors.white24,
                                        size: 32.sp,
                                      ),
                                    );
                                  },
                                ),
                        ),
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withOpacity(0.05),
                                  Colors.black.withOpacity(0.7),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 12.h,
                          left: 12.w,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 10.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                              ),
                            ),
                            child: Text(
                              (album.status.isEmpty ? 'Pending' : album.status)
                                  .toUpperCase(),
                              style: TextStyle(
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        // Uploaded date at bottom
                        if (formattedDate.isNotEmpty)
                          Positioned(
                            left: 14.w,
                            right: 14.w,
                            bottom: 14.h,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    size: 11.sp,
                                    color: Colors.white70,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    formattedDate,
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ]),
                    ))),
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
