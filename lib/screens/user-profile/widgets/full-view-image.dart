import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/models/portfolio-images.dart';
import 'package:photo_view/photo_view.dart';
import 'package:qap/not-used-screen/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:qap/common.dart';

class PhotographerPortfolioImageView extends StatefulWidget {
  PhotographerPortfolioImageView({
    super.key,
    this.currentIndex,
    required this.images,
    this.showStatus = false,
  });
  final List<PortfolioImage> images;
  final int? currentIndex;

  final bool showStatus;

  @override
  State<PhotographerPortfolioImageView> createState() =>
      _PhotographerPortfolioImageViewState();
}

class _PhotographerPortfolioImageViewState
    extends State<PhotographerPortfolioImageView> {
  late PageController pageController;
  late int currentPageIndex;

  @override
  void initState() {
    super.initState();
    currentPageIndex = widget.currentIndex ?? 0;
    pageController = PageController(initialPage: currentPageIndex);
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  String? _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      final parsed = DateTime.tryParse(dateString);
      if (parsed == null) return dateString;
      return dateConverter(parsed);
    } catch (e) {
      return dateString;
    }
  }

  String _getStatusLabel(PortfolioImage image) {
    if (image.status == null || image.status!.isEmpty) {
      return 'Pending Approval';
    }
    final status = image.status!.toLowerCase();
    if (status == 'approved' || status == 'published') {
      return 'Published';
    }
    return 'Pending Approval';
  }

  @override
  Widget build(BuildContext context) {
    print("currentIndex is ${widget.currentIndex}");
    final currentImage = widget.images[currentPageIndex];

    return Scaffold(
      appBar: AppBar(),
      body: Container(
        child: Column(
          children: [
            Container(
              height: MediaQuery.of(context).size.height * 0.6,
              child: PageView.builder(
                controller: pageController,
                itemCount: widget.images.length,
                onPageChanged: (index) {
                  setState(() {
                    currentPageIndex = index;
                  });
                  print('index is $index');
                },
                itemBuilder: (context, index) {
                  final img = widget.images[index];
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
                            builder: (context) => VideoPlayerScreen(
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
                      imageProvider: CachedNetworkImageProvider(
                          widget.images[index].file!),
                      enableRotation: true,
                    );
                  }
                },
              ),
            ),
            Container(
              padding: EdgeInsets.only(
                top: 10.h,
              ),
              child: SmoothPageIndicator(
                  controller: pageController,
                  count: widget.images.length,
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
            // Information section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date and Location row
                  if (currentImage.dateAdded != null ||
                      currentImage.location != null)
                    Row(
                      children: [
                        if (currentImage.dateAdded != null) ...[
                          Icon(
                            Icons.calendar_today,
                            size: 16.sp,
                            color: Colors.grey[600],
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            _formatDate(currentImage.dateAdded) ??
                                currentImage.dateAdded!,
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                        if (currentImage.dateAdded != null &&
                            currentImage.location != null)
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            child: Container(
                              width: 4.w,
                              height: 4.h,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        if (currentImage.location != null) ...[
                          Icon(
                            Icons.location_on,
                            size: 16.sp,
                            color: Colors.grey[600],
                          ),
                          SizedBox(width: 6.w),
                          Expanded(
                            child: Text(
                              currentImage.location!,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.grey[700],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  // Status row (only if showStatus is true)
                  if (widget.showStatus) ...[
                    if (currentImage.dateAdded != null ||
                        currentImage.location != null)
                      SizedBox(height: 12.h),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusLabel(currentImage) == 'Published'
                                ? Colors.green.withOpacity(0.1)
                                : Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6.r),
                            border: Border.all(
                              color:
                                  _getStatusLabel(currentImage) == 'Published'
                                      ? Colors.green
                                      : Colors.orange,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getStatusLabel(currentImage) == 'Published'
                                    ? Icons.check_circle
                                    : Icons.pending,
                                size: 14.sp,
                                color:
                                    _getStatusLabel(currentImage) == 'Published'
                                        ? Colors.green
                                        : Colors.orange,
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                _getStatusLabel(currentImage),
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: _getStatusLabel(currentImage) ==
                                          'Published'
                                      ? Colors.green[700]
                                      : Colors.orange[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
