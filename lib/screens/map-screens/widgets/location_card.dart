import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/screens/saved-locations/controller/saved_locations_controller.dart';
import 'package:qap/screens/saved-locations/widgets/save_to_collection_sheet.dart';
import 'package:qap/splash/auth_controller.dart';
import '../../../not-used-screen/homescreen/models/mapLocation.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:share_plus/share_plus.dart';

class LocationCard extends StatefulWidget {
  final ExploreLocation location;
  final VoidCallback onTap;
  final bool animateOnBuild;
  final bool smallCard;
  final bool isWeb;
  final void Function(bool liked)? onLikeChanged;

  const LocationCard({
    super.key,
    required this.location,
    required this.onTap,
    this.animateOnBuild = true,
    this.onLikeChanged,
    this.smallCard = false,
    this.isWeb = false,
  });

  @override
  State<LocationCard> createState() => _LocationCardState();
}

class _LocationCardState extends State<LocationCard> {
  final SavedLocationsController savedController =
      Get.find<SavedLocationsController>();
  final AuthController authController = Get.find<AuthController>();
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<String> get imageUrls => widget.location.images
      .where((img) => img.file != null && img.file!.isNotEmpty)
      .map((img) => img.file!)
      .toList();

  @override
  Widget build(BuildContext context) {
    final int totalGoogleReviews =
        widget.location.googleRating == "0.0" ? 0 : 5;

    final double googleStars =
        double.parse(widget.location.googleRating ?? "0.0") *
            totalGoogleReviews;

    final double appStars = (widget.location.averageRating ?? 0.0) *
        (widget.location.totalReview ?? 0);

    final int totalReviews =
        (widget.location.totalReview ?? 0) + totalGoogleReviews;

    final double combinedAverage =
        totalReviews == 0 ? 0.0 : (appStars + googleStars) / totalReviews;

    final card = InkWell(
      onTap: widget.onTap,
      child: Container(
          margin: const EdgeInsets.only(bottom: 16),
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
              imageUrls.isEmpty
                  ? Stack(children: [
                      Container(
                        height: 120,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[800],
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.grey,
                          size: 40,
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: widget.smallCard == false ? 12 : null,
                        left: widget.smallCard == false ? null : 12,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildShareButton(),
                            if (authController.isLoggedIn.value &&
                                widget.location.isGooglePlace != true)
                              const SizedBox(width: 8),
                            if (authController.isLoggedIn.value &&
                                widget.location.isGooglePlace != true)
                              _buildSaveButton(),
                          ],
                        ),
                      ),
                    ])
                  : SizedBox(
                      height: widget.smallCard ? 120 : 200,
                      width: double.infinity,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: imageUrls.length,
                        itemBuilder: (context, index) {
                          final img = widget.location.images[index];
                          return Stack(
                            children: [
                              ClipRRect(
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(16),
                                    topRight: Radius.circular(16),
                                  ),
                                  child: CachedNetworkImage(
                                    imageUrl: imageUrls[index],
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: 210,
                                    placeholder: (context, url) =>
                                        Shimmer.fromColors(
                                      baseColor: Colors.grey[300]!,
                                      highlightColor: Colors.grey[100]!,
                                      child: Container(
                                        width: double.infinity,
                                        height: 210,
                                        color: Colors.grey[300],
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        Container(
                                      color: Colors.grey[200],
                                      child: const Icon(
                                          Icons.image_not_supported,
                                          size: 48,
                                          color: Colors.grey),
                                    ),
                                  )),
                              // Credit overlay
                              if (img.metaData != null &&
                                  img.metaData!['credit'] != null &&
                                  img.metaData!['credit'].toString().isNotEmpty)
                                Positioned(
                                  top: 8,
                                  left: 0,
                                  right: 0,
                                  child: Center(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.black.withValues(alpha: 0.4),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        '© ${img.metaData!['credit']}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              if (imageUrls.length > 1)
                                Positioned(
                                  bottom: 8,
                                  right: 18,
                                  child: SmoothPageIndicator(
                                    controller: _pageController,
                                    count: imageUrls.length,
                                    effect: const ExpandingDotsEffect(
                                      dotHeight: 7,
                                      dotWidth: 7,
                                      activeDotColor: Colors.white,
                                      dotColor: Colors.white38,
                                    ),
                                  ),
                                ),
                              Positioned(
                                top: 12,
                                right: widget.smallCard == false ? 12 : null,
                                left: widget.smallCard == false ? null : 12,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildShareButton(),
                                    if (authController.isLoggedIn.value &&
                                        widget.location.isGooglePlace != true)
                                      const SizedBox(width: 8),
                                    if (authController.isLoggedIn.value &&
                                        widget.location.isGooglePlace != true)
                                      _buildSaveButton(),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
              // Content
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: MediaQuery.of(context).size.width * 0.45,
                          child: Text(
                            widget.location.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppStyles.bodyBold(color: Colors.white),
                          ),
                        ),
                        Row(
                          children: [
                            Icon(Icons.star_rounded,
                                color: Colors.amber, size: 20),
                            SizedBox(width: 2),
                            Text(
                              combinedAverage.toStringAsFixed(1) +
                                  " ($totalReviews)",
                              style: AppStyles.body(
                                  color: ColorConsts.kBodyTextColor),
                            ),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.grey,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        SizedBox(
                          width: widget.isWeb
                              ? MediaQuery.of(context).size.width * 0.07
                              : widget.smallCard
                                  ? MediaQuery.of(context).size.width * 0.4
                                  : MediaQuery.of(context).size.width * 0.7,
                          child: Text(
                            widget.location.address ?? "",
                            overflow: TextOverflow.ellipsis,
                            style: AppStyles.h10(color: Colors.grey),
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ],
          )),
    );

    // Padding(
    //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    //   child: Material(
    //     color: Colors.white,
    //     elevation: 2.5,
    //     borderRadius: BorderRadius.circular(18),
    //     child: InkWell(
    //       borderRadius: BorderRadius.circular(18),
    //       onTap: widget.onTap,
    //       child: Column(
    //         crossAxisAlignment: CrossAxisAlignment.start,
    //         children: [
    //           // Image slider
    //           if (imageUrls.isNotEmpty)
    //             ClipRRect(
    //               borderRadius: BorderRadius.circular(18),
    //               child: Stack(
    //                 children: [
    //                   SizedBox(
    //                     height: 210,
    //                     width: double.infinity,
    //                     child: PageView.builder(
    //                       controller: _pageController,
    //                       itemCount: imageUrls.length,
    //                       onPageChanged: (i) =>
    //                           setState(() => _currentIndex = i),
    //                       itemBuilder: (context, index) {
    //                         final img = widget.location.images[index];
    //                         return Stack(
    //                           children: [
    //                             CachedNetworkImage(
    //                               imageUrl: imageUrls[index],
    //                               fit: BoxFit.cover,
    //                               width: double.infinity,
    //                               height: 210,
    //                               placeholder: (context, url) =>
    //                                   Shimmer.fromColors(
    //                                 baseColor: Colors.grey[300]!,
    //                                 highlightColor: Colors.grey[100]!,
    //                                 child: Container(
    //                                   width: double.infinity,
    //                                   height: 210,
    //                                   color: Colors.grey[300],
    //                                 ),
    //                               ),
    //                               errorWidget: (context, url, error) =>
    //                                   Container(
    //                                 color: Colors.grey[200],
    //                                 child: const Icon(Icons.image_not_supported,
    //                                     size: 48, color: Colors.grey),
    //                               ),
    //                             ),
    //                             // Credit overlay
    //                             if (img.metaData != null &&
    //                                 img.metaData!['credit'] != null &&
    //                                 img.metaData!['credit']
    //                                     .toString()
    //                                     .isNotEmpty)
    //                               Positioned(
    //                                 top: 8,
    //                                 left: 0,
    //                                 right: 0,
    //                                 child: Center(
    //                                   child: Container(
    //                                     padding: const EdgeInsets.symmetric(
    //                                       horizontal: 8,
    //                                       vertical: 4,
    //                                     ),
    //                                     decoration: BoxDecoration(
    //                                       color: Colors.black.withOpacity(0.4),
    //                                       borderRadius:
    //                                           BorderRadius.circular(4),
    //                                     ),
    //                                     child: Text(
    //                                       '© ${img.metaData!['credit']}',
    //                                       style: const TextStyle(
    //                                         color: Colors.white,
    //                                         fontSize: 11,
    //                                         fontWeight: FontWeight.w500,
    //                                       ),
    //                                     ),
    //                                   ),
    //                                 ),
    //                               ),
    //                           ],
    //                         );
    //                       },
    //                     ),
    //                   ),
    //                   // Gradient overlay for text readability
    //                   Positioned(
    //                     left: 0,
    //                     right: 0,
    //                     bottom: 0,
    //                     height: 70,
    //                     child: Container(
    //                       decoration: const BoxDecoration(
    //                         borderRadius: BorderRadius.only(
    //                           bottomLeft: Radius.circular(18),
    //                           bottomRight: Radius.circular(18),
    //                         ),
    //                         gradient: LinearGradient(
    //                           begin: Alignment.bottomCenter,
    //                           end: Alignment.topCenter,
    //                           colors: [
    //                             Color.fromARGB(200, 0, 0, 0),
    //                             Colors.transparent,
    //                           ],
    //                         ),
    //                       ),
    //                     ),
    //                   ),
    //                   // Name and address overlay
    //                   Positioned(
    //                     left: 18,
    //                     right: 18,
    //                     bottom: 16,
    //                     child: Column(
    //                       crossAxisAlignment: CrossAxisAlignment.start,
    //                       children: [
    //                         Text(
    //                           widget.location.name,
    //                           style: const TextStyle(
    //                             fontWeight: FontWeight.w600,
    //                             fontSize: 19,
    //                             color: Colors.white,
    //                             letterSpacing: -0.2,
    //                             shadows: [
    //                               Shadow(
    //                                 color: Colors.black54,
    //                                 blurRadius: 6,
    //                                 offset: Offset(0, 2),
    //                               ),
    //                             ],
    //                           ),
    //                           maxLines: 1,
    //                           overflow: TextOverflow.ellipsis,
    //                         ),
    //                         const SizedBox(height: 4),
    //                         Row(
    //                           children: [
    //                             const Icon(Icons.location_on,
    //                                 size: 15, color: Colors.white70),
    //                             const SizedBox(width: 4),
    //                             Expanded(
    //                               child: Text(
    //                                 widget.location.address ?? "",
    //                                 style: const TextStyle(
    //                                   color: Colors.white70,
    //                                   fontSize: 13,
    //                                   fontWeight: FontWeight.w400,
    //                                   shadows: [
    //                                     Shadow(
    //                                       color: Colors.black38,
    //                                       blurRadius: 4,
    //                                       offset: Offset(0, 1),
    //                                     ),
    //                                   ],
    //                                 ),
    //                                 maxLines: 2,
    //                                 overflow: TextOverflow.ellipsis,
    //                               ),
    //                             ),
    //                           ],
    //                         ),
    //                       ],
    //                     ),
    //                   ),
    //                   // Page indicator
    //                   if (imageUrls.length > 1)
    //                     Positioned(
    //                       bottom: 8,
    //                       right: 18,
    //                       child: SmoothPageIndicator(
    //                         controller: _pageController,
    //                         count: imageUrls.length,
    //                         effect: const ExpandingDotsEffect(
    //                           dotHeight: 7,
    //                           dotWidth: 7,
    //                           activeDotColor: Colors.white,
    //                           dotColor: Colors.white38,
    //                         ),
    //                       ),
    //                     ),
    //                   // Favorite button
    //                   Positioned(
    //                     top: 12,
    //                     left: 12, // changed from right: 12 to left: 12
    //                     child: GestureDetector(
    //                       onTap: _likeLoading
    //                           ? null
    //                           : () async {
    //                               setState(() {
    //                                 isFavorite = !isFavorite;
    //                                 _likeLoading = true;
    //                               });
    //                               // Optimistic update, call backend
    //                               final backendResult =
    //                                   await _likeOrUnlikeLocation(isFavorite);
    //                               if (!backendResult) {
    //                                 // Revert if failed
    //                                 setState(() {
    //                                   isFavorite = !isFavorite;
    //                                 });
    //                               }
    //                               setState(() {
    //                                 _likeLoading = false;
    //                               });
    //                               if (widget.onLikeChanged != null) {
    //                                 widget.onLikeChanged!(isFavorite);
    //                               }
    //                             },
    //                       child: Container(
    //                         decoration: BoxDecoration(
    //                           color: Colors.black.withOpacity(0.18),
    //                           shape: BoxShape.circle,
    //                           boxShadow: [
    //                             BoxShadow(
    //                               color: Colors.black.withOpacity(0.10),
    //                               blurRadius: 6,
    //                               offset: const Offset(0, 2),
    //                             ),
    //                           ],
    //                         ),
    //                         padding: const EdgeInsets.all(8),
    //                         child: Icon(
    //                           isFavorite
    //                               ? Icons.favorite
    //                               : Icons.favorite_border,
    //                           color:
    //                               isFavorite ? Colors.redAccent : Colors.white,
    //                           size: 22,
    //                         ),
    //                       ),
    //                     ),
    //                   ),
    //                 ],
    //               ),
    //             )
    //           else
    //             // Fallback if no images
    //             Container(
    //               height: 210,
    //               width: double.infinity,
    //               decoration: BoxDecoration(
    //                 color: Colors.grey[200],
    //                 borderRadius: const BorderRadius.only(
    //                   topLeft: Radius.circular(18),
    //                   topRight: Radius.circular(18),
    //                 ),
    //               ),
    //               child: const Center(
    //                 child: Icon(Icons.image, size: 48, color: Colors.grey),
    //               ),
    //             ),
    //           // Optionally, add more info or actions below the slider
    //         ],
    //       ),
    //     ),
    //   ),
    // );

    if (!widget.animateOnBuild) return card;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: child,
        );
      },
      child: card,
    );
  }

  Widget _buildSaveButton() {
    return Obx(() {
      final bool controllerSaved =
          savedController.isLocationSaved(widget.location.id);
      final bool hasMembership =
          savedController.locationMembership.containsKey(widget.location.id);
      final bool fallback = widget.location.saved && !hasMembership;
      final bool isSaved = controllerSaved || fallback;
      final bool isSaving =
          savedController.isSavingLocation(widget.location.id);
      return GestureDetector(
        // onTap: isSaving ? null : () => _handleQuickSave(context),
        onTap: isSaving
            ? null
            : () {
                widget.location.saved = !widget.location.saved;
                _openSaveSheet();
              },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.5),
            shape: BoxShape.circle,
          ),
          child: isSaving
              ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                  color: Colors.white,
                  size: 20,
                ),
        ),
      );
    });
  }

  // Future<void> _handleQuickSave(context) async {
  //   final bool currentlySaved =
  //       savedController.isLocationSaved(widget.location.id) ||
  //           widget.location.saved;
  //   final success =
  //       await savedController.toggleQuickSave(widget.location, context);
  //   if (success) {
  //     widget.location.saved = !currentlySaved;
  //     widget.onLikeChanged?.call(!currentlySaved);
  //   }
  // }

  void _openSaveSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (context) => SaveToCollectionSheet(location: widget.location),
    );
  }

  Widget _buildShareButton() {
    return GestureDetector(
      onTap: _shareLocation,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.share,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }

  Future<void> _shareLocation() async {
    try {
      // Generate the location URL
      final baseUrl = kIsWeb ? Uri.base.origin : 'https://qap.qa';
      final locationUrl = '$baseUrl/location/${widget.location.slug}';

      final box = context.findRenderObject() as RenderBox?;

      final result = await Share.shareUri(
        Uri.parse(locationUrl),
        sharePositionOrigin:
            box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      );

      if (result.status == ShareResultStatus.success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location link shared successfully'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share location: $e'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }
}

// Polished card with scale/tap feedback
class _PolishedCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const _PolishedCard({required this.child, required this.onTap});

  @override
  State<_PolishedCard> createState() => _PolishedCardState();
}

class _PolishedCardState extends State<_PolishedCard>
    with SingleTickerProviderStateMixin {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails d) => setState(() => _scale = 0.97);
  void _onTapUp(TapUpDetails d) => setState(() => _scale = 1.0);
  void _onTapCancel() => setState(() => _scale = 1.0);

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _scale,
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.white,
        elevation: 2,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: widget.onTap,
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          child: widget.child,
        ),
      ),
    );
  }
}
