import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:video_player/video_player.dart';
import 'package:localstorage/localstorage.dart';
import 'package:qpc/Utils/consts/alignment_consts.dart';
import 'package:qpc/Utils/consts/color_consts.dart';
import 'package:qpc/models/portfolio-images.dart';
import 'package:photo_view/photo_view.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class PhotographerPortfolioMobile extends StatelessWidget {
  PhotographerPortfolioMobile({super.key, required this.images});
  final List<PortfolioImage> images;

  Widget _buildVideoThumbnail(PortfolioImage img) {
    return Container(
        height: 150,
        width: 150,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Video thumbnail
            (img.thumbnail != null && img.thumbnail.toString().isNotEmpty)
                ? CachedNetworkImage(
                    imageUrl: img.thumbnail.toString(),
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) {
                      return img.file != null && img.file.toString().isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: img.file.toString(),
                              fit: BoxFit.cover,
                            )
                          : Container(
                              color: ColorConsts.kCardsColor,
                              child: const Icon(
                                Icons.videocam,
                                color: Colors.white70,
                                size: 40,
                              ),
                            );
                    },
                  )
                : img.file != null && img.file.toString().isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: img.file.toString(),
                        fit: BoxFit.cover,
                      )
                    : Container(
                        color: ColorConsts.kCardsColor,
                        child: const Icon(
                          Icons.videocam,
                          color: Colors.white70,
                          size: 40,
                        ),
                      ),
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
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.videocam, color: Colors.white, size: 10),
                    SizedBox(width: 4),
                    Text(
                      "VIDEO",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(),
        body: Padding(
          padding: EdgeInsets.all(10),
          child: MasonryGridView.builder(
            gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Number of columns
            ),
            itemCount: images.length,
            mainAxisSpacing: 10, // Vertical spacing
            crossAxisSpacing: 10, // Horizontal spacing
            itemBuilder: (context, index) {
              final img = images[index];
              final isVideo = img.type != null &&
                  img.type!.toLowerCase() == 'video' &&
                  img.videoUrl != null &&
                  img.videoUrl!.isNotEmpty;

              return GestureDetector(
                onTap: () {
                  if (isVideo) {
                    // Open video player
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => _VideoPlayerScreen(
                          videoUrl: img.videoUrl!,
                          title: 'Video',
                        ),
                      ),
                    );
                  } else {
                    // Filter out videos for image gallery
                    final imagesOnly = images
                        .where((e) =>
                            e.type == null || e.type!.toLowerCase() != 'video')
                        .toList();
                    final imageIndex = imagesOnly.indexOf(img);

                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => PhotographerPortfolioImageView(
                              currentIndex: imageIndex >= 0 ? imageIndex : 0,
                              images: imagesOnly,
                            )));
                  }
                },
                child: ClipRRect(
                  borderRadius:
                      BorderRadius.circular(AlignmentConstants.borderRadius),
                  child: isVideo
                      ? _buildVideoThumbnail(img)
                      : Image.network(
                          img.file!,
                          fit: BoxFit.contain, // Maintain original dimensions
                        ),
                ),
              );
            },
          ),
        ));
  }
}

class PhotographerPortfolioImageView extends StatelessWidget {
  PhotographerPortfolioImageView(
      {super.key, this.currentIndex, required this.images});
  final List<PortfolioImage> images;
  final int? currentIndex;
  @override
  Widget build(BuildContext context) {
    PageController pageController = PageController(initialPage: currentIndex!);

    print("currentIndex is $currentIndex");
    return Scaffold(
      appBar: AppBar(),
      body: Container(
        // color: Colors.black.withOpacity(0.8),
        // padding: const EdgeInsets.only(top: 20),
        child: Column(
          children: [
            Container(
              height: MediaQuery.of(context).size.height * 0.6,
              child: PageView.builder(
                controller: pageController,
                itemCount: images.length,
                onPageChanged: (index) {
                  print('index is $index');
                },
                itemBuilder: (context, index) {
                  final img = images[index];
                  final isVideo = img.type != null &&
                      img.type!.toLowerCase() == 'video' &&
                      img.videoUrl != null &&
                      img.videoUrl!.isNotEmpty;

                  if (isVideo) {
                    // Show video thumbnail with play button
                    return GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => _VideoPlayerScreen(
                              videoUrl: img.videoUrl!,
                              title: 'Video',
                            ),
                          ),
                        );
                      },
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Video thumbnail
                          (img.thumbnail != null &&
                                  img.thumbnail.toString().isNotEmpty)
                              ? CachedNetworkImage(
                                  imageUrl: img.thumbnail.toString(),
                                  fit: BoxFit.contain,
                                  errorWidget: (context, url, error) {
                                    return img.file != null &&
                                            img.file.toString().isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: img.file.toString(),
                                            fit: BoxFit.contain,
                                          )
                                        : Container(
                                            color: ColorConsts.kCardsColor,
                                            child: const Icon(
                                              Icons.videocam,
                                              color: Colors.white70,
                                              size: 40,
                                            ),
                                          );
                                  },
                                )
                              : img.file != null &&
                                      img.file.toString().isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: img.file.toString(),
                                      fit: BoxFit.contain,
                                    )
                                  : Container(
                                      color: ColorConsts.kCardsColor,
                                      child: const Icon(
                                        Icons.videocam,
                                        color: Colors.white70,
                                        size: 40,
                                      ),
                                    ),
                          // Play button overlay
                          Container(
                            color: Colors.black26,
                            child: const Center(
                              child: Icon(
                                Icons.play_circle_filled,
                                color: Colors.white,
                                size: 80,
                              ),
                            ),
                          ),
                          // Video indicator badge
                          Positioned(
                            top: 16,
                            left: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.videocam,
                                      color: Colors.white, size: 12),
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
                    );
                  } else {
                    return PhotoView(
                      imageProvider:
                          CachedNetworkImageProvider(images[index].file!),
                      enableRotation: true,
                    );
                  }
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.only(
                top: 10,
              ),
              child: SmoothPageIndicator(
                  controller: pageController,
                  count: images.length,
                  axisDirection: Axis.horizontal,
                  effect: const ScrollingDotsEffect(
                    activeDotColor: ColorConsts.kHeadingsAndLogosColor,
                    activeStrokeWidth: 2.6,
                    activeDotScale: 1.3,
                    maxVisibleDots: 5,
                    radius: 8,
                    spacing: 3,
                    dotHeight: 8,
                    dotWidth: 8,
                  )),
            ),
          ],
        ),
      ),
    );
  }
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
