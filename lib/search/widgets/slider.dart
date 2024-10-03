import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/default_image_placeholder.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:shimmer/shimmer.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';

class ImagesSlider extends StatefulWidget {
  ImagesSlider({this.portfolio, super.key});
  PhotographerFullProfile? portfolio;

  @override
  State<ImagesSlider> createState() => _ImagesSliderState();
}

class _ImagesSliderState extends State<ImagesSlider> {
  @override
  Widget build(BuildContext context) {
    return widget.portfolio!.portfolioImages!.isEmpty
        ? widget.portfolio!.coverPhoto == null
            ? defaultImagePlaceholder()
            : Container(
                height: 200,
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(AlignmentConstants.borderRadius),
                  image: DecorationImage(
                    image: CachedNetworkImageProvider(
                        widget.portfolio!.coverPhoto == null
                            ? 'https://via.placeholder.com/150'
                            : "${widget.portfolio!.coverPhoto}"),
                    fit: BoxFit.cover,
                  ),
                ),
              )
        : CarouselSlider(
            options: CarouselOptions(
              aspectRatio: 16 / 9,
              animateToClosest: false,
              viewportFraction: 1.0,
              autoPlay: true,
              height: 330,
              autoPlayInterval: const Duration(seconds: 4),
              autoPlayAnimationDuration: const Duration(milliseconds: 300),
              autoPlayCurve: Curves.fastOutSlowIn,
              enlargeCenterPage: true,
              scrollDirection: Axis.horizontal,
            ),
            items: widget.portfolio!.portfolioImages?.map((i) {
              return Builder(
                builder: (BuildContext context) {
                  return Container(
                    width: MediaQuery.of(context).size.width,
                    margin: const EdgeInsets.symmetric(horizontal: 5.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: GestureDetector(
                      onTap: () {
                        showDialog(
                            barrierColor: Colors.black.withOpacity(0.6),
                            context: context,
                            builder: (context) {
                              int? currentIndex = widget
                                  .portfolio!.portfolioImages!
                                  .indexWhere((element) => element.id == i.id);

                              return StatefulBuilder(
                                  builder: (context, setState) {
                                return Stack(
                                  children: [
                                    BackdropFilter(
                                      filter: ImageFilter.blur(
                                          sigmaX: 5.0, sigmaY: 5.0),
                                      child: AlertDialog(
                                        insetPadding: const EdgeInsets.only(
                                            left: 21,
                                            right: 21,
                                            bottom: 120,
                                            top: 10),
                                        contentPadding: const EdgeInsets.all(0),
                                        backgroundColor:
                                            ColorConsts.kBackgroundColor,
                                        content: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Positioned(
                                              child: CachedNetworkImage(
                                                imageUrl: widget
                                                        .portfolio!
                                                        .portfolioImages![
                                                            currentIndex!]
                                                        .file ??
                                                    '',
                                                fit: BoxFit.contain,
                                                height: 400,
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.95,
                                              ),
                                            ),
                                            Positioned(
                                              left: 0,
                                              child: IconButton(
                                                icon: const Icon(
                                                  Icons.arrow_back_ios,
                                                  size: 20,
                                                  color: ColorConsts
                                                      .kHeadingsAndLogosColor,
                                                ),
                                                onPressed: () {
                                                  setState(() {
                                                    currentIndex =
                                                        ((currentIndex! - 1) %
                                                            (widget
                                                                .portfolio!
                                                                .portfolioImages!
                                                                .length));
                                                  });
                                                },
                                              ),
                                            ),
                                            Positioned(
                                              right: 0,
                                              child: IconButton(
                                                icon: const Icon(
                                                  Icons.arrow_forward_ios,
                                                  size: 20,
                                                  color: ColorConsts
                                                      .kHeadingsAndLogosColor,
                                                ),
                                                onPressed: () {
                                                  setState(() {
                                                    currentIndex =
                                                        ((currentIndex! + 1) %
                                                            (widget
                                                                .portfolio!
                                                                .portfolioImages!
                                                                .length));
                                                  });
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              });
                            });
                      },
                      child: CachedNetworkImage(
                        imageUrl: i.file ?? '',
                        useOldImageOnUrlChange: true,
                        fit: BoxFit.fitHeight,
                        placeholder: (context, url) => Center(
                          child: Shimmer.fromColors(
                            baseColor: Colors.grey,
                            highlightColor: Colors.black,
                            child: Container(
                              height: 300,
                              width: MediaQuery.of(context).size.width,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                        //retry the image loading
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          );
  }
}



// class ImageSlider extends StatefulWidget {
//   ImageSlider(list, {super.key, this.portflio});
//   List<PortfolioImage>? portflio;

//   @override
//   State<ImageSlider> createState() => _PortfolioScrollState();
// }

// class _PortfolioScrollState extends State<ImageSlider> {
//   int _currentPage = 0;
//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       alignment: Alignment.center,
//       children: [
//         SizedBox(
//           height: 310,
//           child: PageView.builder(
//             itemCount: widget.portflio!.length,
//             onPageChanged: (index) {
//               setState(() {
//                 _currentPage = index - 1;
//               });
//             },
//             itemBuilder: (context, index) {
//               return Container(
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(7.0),
//                 ),
//                 child: FadeInImage.memoryNetwork(
//                   placeholder: kTransparentImage,
//                   image: widget.portflio![_currentPage].file!,
//                 ),
//               );
//             },
//           ),
//         ),
//         Positioned(
//           left: 0,
//           child: IconButton(
//             icon: const Icon(
//               Icons.arrow_back_ios,
//               size: 18,
//               color: ColorConsts.kHeadingsAndLogosColor,
//             ),
//             onPressed: () {
//               if (_currentPage > 0) {
//                 setState(() {
//                   _currentPage--;
//                 });
//               }
//             },
//           ),
//         ),
//         Positioned(
//           right: 0,
//           child: IconButton(
//             icon: const Icon(
//               Icons.arrow_forward_ios,
//               size: 18,
//               color: ColorConsts.kHeadingsAndLogosColor,
//             ),
//             onPressed: () {
//               if (_currentPage < widget.portflio!.length - 1) {
//                 setState(() {
//                   _currentPage++;
//                 });
//               }
//             },
//           ),
//         ),
//       ],
//     );
//   }
// }
