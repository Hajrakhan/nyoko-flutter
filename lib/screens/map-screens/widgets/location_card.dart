import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qpc/Utils/consts/app_styles.dart';
import 'package:qpc/screens/map-screens/controller/map_controller.dart';
import 'package:qpc/splash/auth_controller.dart';
import '../../../not-used-screen/homescreen/models/mapLocation.dart';
import 'dart:ui';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:qpc/backend/search.dart';

class LocationCard extends StatefulWidget {
  final ExploreLocation location;
  final VoidCallback onTap;
  final bool animateOnBuild;
  bool? smallCard;
  bool? isWeb;
  final void Function(bool liked)? onLikeChanged;

  LocationCard({
    Key? key,
    required this.location,
    required this.onTap,
    this.animateOnBuild = true,
    this.onLikeChanged,
    this.smallCard = false,
    this.isWeb = false,
  }) : super(key: key);

  @override
  State<LocationCard> createState() => _LocationCardState();
}

class _LocationCardState extends State<LocationCard> {
  MapController homeController = Get.find();
  int _currentIndex = 0;
  late final PageController _pageController;
  late bool isFavorite;
  bool _likeLoading = false;
  final SearchData _searchData = SearchData();

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    isFavorite = widget.location.liked;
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
                  ? Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.grey,
                        size: 40,
                      ),
                    )
                  : SizedBox(
                      height: widget.smallCard! ? 120 : 200,
                      width: double.infinity,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: imageUrls.length,
                        onPageChanged: (i) => setState(() => _currentIndex = i),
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
                                        color: Colors.black.withOpacity(0.4),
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
                              if (Get.find<AuthController>().isLoggedIn.value)
                                Positioned(
                                  top: 12,
                                  right: widget.smallCard! == false ? 12 : null,
                                  left: widget.smallCard! == false ? null : 12,
                                  child: GestureDetector(
                                    onTap: _likeLoading
                                        ? null
                                        : () async {
                                            setState(() {
                                              isFavorite = !isFavorite;
                                              _likeLoading = true;
                                            });
                                            // Optimistic update, call backend
                                            final backendResult =
                                                await _likeOrUnlikeLocation(
                                                    isFavorite);
                                            if (!backendResult) {
                                              // Revert if failed
                                              setState(() {
                                                isFavorite = !isFavorite;
                                              });
                                            }
                                            setState(() {
                                              _likeLoading = false;
                                            });
                                            if (widget.onLikeChanged != null) {
                                              widget.onLikeChanged!(isFavorite);
                                            }

                                            homeController
                                                .fetchLikedMapLocations();
                                          },
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.5),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        isFavorite
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: isFavorite
                                            ? Colors.red
                                            : Colors.white,
                                        size: 20,
                                      ),
                                    ),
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
                    Text(
                      widget.location.name,
                      style: AppStyles.bodyBold(color: Colors.white),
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
                          width: widget.isWeb!
                              ? MediaQuery.of(context).size.width * 0.07
                              : widget.smallCard!
                                  ? MediaQuery.of(context).size.width * 0.4
                                  : MediaQuery.of(context).size.width * 0.7,
                          child: Text(
                            widget.location.address ?? "",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppStyles.body(color: Colors.grey),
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

  Future<bool> _likeOrUnlikeLocation(bool like) async {
    try {
      return await _searchData.likeLocation(widget.location.id);
    } catch (_) {
      return false;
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
