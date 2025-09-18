import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/not-used-screen/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:nyoko/models/portfolio-images.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

class ImageGridView extends StatelessWidget {
  final List<dynamic> images;
  final bool isLoading;
  final bool hasMore;
  final VoidCallback onLoadMore;
  final bool showBookmarkButton;
  final bool showCategoryLabel;
  final String emptyMessage;
  final double aspectRatio;
  final double spacing;

  const ImageGridView({
    Key? key,
    required this.images,
    required this.isLoading,
    required this.hasMore,
    required this.onLoadMore,
    this.showBookmarkButton = true,
    this.showCategoryLabel = true,
    this.emptyMessage = 'No images found.',
    this.aspectRatio = 0.85,
    this.spacing = 14,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty && isLoading) {
      return _buildShimmerLoading();
    }

    if (images.isEmpty) {
      return Center(child: Text(emptyMessage));
    }

    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: aspectRatio,
          ),
          itemCount: images.length,
          itemBuilder: (context, index) {
            final img = images[index];
            final portfolioImages = images
                .map((image) => PortfolioImage(
                      id: image.id,
                      file: image.file,
                      thumbnail: image.thumbnail,
                    ))
                .toList();

            return GestureDetector(
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => PhotographerPortfolioImageView(
                        currentIndex: index, images: portfolioImages)));
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: img.file,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[200],
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[200],
                        child: const Icon(Icons.broken_image,
                            size: 40, color: Colors.grey),
                      ),
                    ),
                    if (showCategoryLabel && img.category != null)
                      Positioned(
                        left: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            img.category.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    if (showBookmarkButton)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () async {
                            final isLoggedIn =
                                Get.find<AuthController>().isLoggedIn.value;
                            if (!isLoggedIn) {
                              GoRouter.of(context)
                                  .go('/${AppRoutes.loginScreen}');
                              return;
                            }
                            int status = await PhotovaultBackend()
                                .bookmarkPicture(img.id);
                            if (status == 201 || status == 200) {
                              img.isBookmarked = !img.isBookmarked;
                              // Notify parent widget to refresh
                              onLoadMore();
                            } else {
                              EasyLoading.showError(
                                  'Failed to update favorite. Please try again.');
                            }
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.8),
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              img.isBookmarked
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: ColorConsts.kHighlightColor,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        if (hasMore)
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : SizedBox(
                  width: 160,
                  child: ElevatedButton(
                    onPressed: onLoadMore,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConsts.kHighlightColor,
                      foregroundColor: ColorConsts.kTextColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      textStyle: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                    child: const Text('Load More'),
                  ),
                ),
      ],
    );
  }

  Widget _buildShimmerLoading() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: aspectRatio,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      },
    );
  }
}
