import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:localstorage/localstorage.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/routes.dart';
import 'package:qap/Utils/functions/api.dart';
import 'package:qap/models/my-submissions.dart';
import 'package:qap/models/portfolio-images.dart';
import 'package:qap/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:qap/not-used-screen/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:qap/screens/settings/profile/controller/user-profile-controller.dart';
import 'package:qap/screens/user-profile/widgets/full-view-image.dart';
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
  late List<MySubmissionList> _submissionList;
  Set<int> _deletingIds = {};

  @override
  void initState() {
    super.initState();
    _submissionList = List.from(widget.submissionList);
  }

  @override
  void didUpdateWidget(AlbumGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.submissionList != widget.submissionList) {
      _submissionList = List.from(widget.submissionList);
    }
  }

  Future<void> _deleteSubmission(MySubmissionList submission) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Delete Submission',
          style: AppStyles.bodyBold(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to delete this submission?',
          style: AppStyles.body(color: Colors.white70),
        ),
        backgroundColor: ColorConsts.kCardsColor,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: AppStyles.body(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Delete',
              style: AppStyles.bodyBold(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _deletingIds.add(submission.id);
    });

    try {
      // Check if this is a video submission
      final isVideo = submission.type != null &&
          submission.type!.toLowerCase() == 'video' &&
          (submission.videoUrl != null && submission.videoUrl!.isNotEmpty);

      // Use different endpoint for videos vs images
      final deletePath = isVideo
          ? '/videos/${submission.id}/delete/'
          : '/files/map-location-image-submission/${submission.id}/delete/';

      final response = await ApiWrapper.delete(
        deletePath,
        isauthenticated: true,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        setState(() {
          _submissionList.removeWhere((item) => item.id == submission.id);
          _deletingIds.remove(submission.id);
        });
        if (mounted) {
          showSnackBar('Submission deleted successfully', true, context);
        }
      } else {
        setState(() {
          _deletingIds.remove(submission.id);
        });
        if (mounted) {
          showSnackBar('Failed to delete submission', false, context);
        }
      }
    } catch (e) {
      setState(() {
        _deletingIds.remove(submission.id);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting submission: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildVideoThumbnail(
      BuildContext context, MySubmissionList submission) {
    final isDeleting = _deletingIds.contains(submission.id);
    return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.grey.shade900,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                GestureDetector(
                  onTap: () {
                    _showVideoPlayer(context, submission);
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16)),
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
                            color: Colors.black.withOpacity(0.2),
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.play_arrow,
                                  color: Colors.white,
                                  size: 32.sp,
                                ),
                              ),
                            ),
                          ),
                          // Delete button overlay
                          Positioned(
                            top: 8.h,
                            right: 8.w,
                            child: GestureDetector(
                              onTap: () => _deleteSubmission(submission),
                              child: Container(
                                padding: EdgeInsets.all(6.w),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: isDeleting
                                    ? SizedBox(
                                        width: 16.w,
                                        height: 16.w,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.w,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            Colors.white,
                                          ),
                                        ),
                                      )
                                    : Icon(
                                        Icons.delete_outline,
                                        color: Colors.white,
                                        size: 18.sp,
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Location name below the video
            if (submission.locationName != null &&
                submission.locationName!.isNotEmpty) ...[
              Padding(
                padding: EdgeInsets.all(12.w),
                child: Text(
                  submission.locationName!,
                  maxLines: 2,
                  style: AppStyles.smallBodyBold(Colors.white),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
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
    if (_submissionList.isEmpty) {
      return _buildUploadButton(
        context,
        () {
          GoRouter.of(context)
              .go('/${AppRoutes.userProfileRoute}/${AppRoutes.addPhotoScreen}');
        },
        "Add to Map",
        isUploading: isUploading,
      );
    }

    return MasonryGridView.builder(
      shrinkWrap: true,
      gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // Number of columns
      ),
      itemCount: widget.showUploadButton
          ? _submissionList.length + 1
          : _submissionList.length,
      mainAxisSpacing: 12.h, // Vertical spacing
      crossAxisSpacing: 12.w, // Horizontal spacing
      itemBuilder: (context, index) {
        final tileHeight = index.isEven ? 220 : 270;
        if (widget.showUploadButton && index == 0) {
          return _buildUploadButton(
            context,
            () {
              GoRouter.of(context).go(
                  '/${AppRoutes.userProfileRoute}/${AppRoutes.addPhotoScreen}');
            },
            "Add to Map",
            isUploading: isUploading,
          );
        }
        final album = widget.showUploadButton
            ? _submissionList[index - 1]
            : _submissionList[index];

        // Check if this is a video based on type field
        final isVideo = album.type != null &&
            album.type!.toLowerCase() == 'video' &&
            (album.videoUrl != null && album.videoUrl!.isNotEmpty);

        if (isVideo) {
          return _buildVideoThumbnail(context, album);
        } else {
          // It's an image
          final isDeleting = _deletingIds.contains(album.id);
          return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.grey.shade900,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      GestureDetector(
                        onTap: () {
                          // Filter only images for the portfolio viewer
                          final images = _submissionList
                              .where((e) =>
                                  e.type == null ||
                                  e.type!.toLowerCase() != 'video')
                              .map((e) => PortfolioImage(
                                    file: e.file.file,
                                    dateAdded: album.dateCreated,
                                    location: album.locationName,
                                  ))
                              .toList();

                          final imageIndex = _submissionList
                              .where((e) =>
                                  e.type == null ||
                                  e.type!.toLowerCase() != 'video')
                              .toList()
                              .indexOf(album);

                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (context) =>
                                  PhotographerPortfolioImageView(
                                    showStatus: true,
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
                        child: ClipRRect(
                          borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(18.r),
                              topRight: Radius.circular(18.r)),
                          child: Container(
                            height: tileHeight.h,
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
                        ),
                      ),
                      // Delete button overlay
                      Positioned(
                        top: 8.h,
                        right: 8.w,
                        child: GestureDetector(
                          onTap: () => _deleteSubmission(album),
                          child: Container(
                            padding: EdgeInsets.all(6.w),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              shape: BoxShape.circle,
                            ),
                            child: isDeleting
                                ? SizedBox(
                                    width: 16.w,
                                    height: 16.w,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.w,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Icon(
                                    Icons.delete_outline,
                                    color: Colors.white,
                                    size: 18.sp,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Location name below the image
                  if (album.locationName != null &&
                      album.locationName!.isNotEmpty) ...[
                    Padding(
                      padding: EdgeInsets.all(12.w),
                      child: Text(
                        album.locationName!,
                        maxLines: 2,
                        style: AppStyles.smallBodyBold(Colors.white),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ));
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
