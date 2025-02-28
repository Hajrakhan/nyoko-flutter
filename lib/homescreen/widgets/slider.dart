import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/portfolio-images.dart';
import 'package:shimmer/shimmer.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class ImagesSlider extends StatefulWidget {
  ImagesSlider(
      {this.portfolio,
      required this.height,
      required this.isPhotographer,
      super.key});
  PhotographerFullProfile? portfolio;
  double height;
  bool isPhotographer;
  @override
  State<ImagesSlider> createState() => _ImagesSliderState();
}

class _ImagesSliderState extends State<ImagesSlider> {
  final controller = PageController(viewportFraction: 0.8, keepPage: true);

  @override
  Widget build(BuildContext context) {
    // Initialize the images list
    List<PortfolioImage> images = [];

// Add the cover photo if it exists
    if (widget.portfolio?.coverPhoto != null) {
      images.add(PortfolioImage(
        id: null,
        user: null,
        file: widget.portfolio!.coverPhoto!,
      ));
    }

    if (widget.portfolio?.portfolioImages != null &&
        widget.isPhotographer == true) {
      images.addAll(widget.portfolio!.portfolioImages!);
    }

    return images.isEmpty
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: defaultCoverImage(height: 200),
          )
        : Column(
            children: [
              Container(
                height: 10,
                width: 20,
                child: PageView.builder(
                  controller: controller,
                  itemCount: images.length,
                  itemBuilder: (x, c) {
                    return const SizedBox();
                  },
                ),
              ),
              CarouselSlider(
                  options: CarouselOptions(
                      aspectRatio: 16 / 9,
                      animateToClosest: false,
                      viewportFraction: 1.0,
                      autoPlay: true,
                      height: widget.height,
                      autoPlayInterval: const Duration(seconds: 4),
                      autoPlayAnimationDuration:
                          const Duration(milliseconds: 300),
                      autoPlayCurve: Curves.fastOutSlowIn,
                      enlargeCenterPage: true,
                      scrollDirection: Axis.horizontal,
                      onPageChanged: (index, reason) {
                        if (index == 0) {
                          controller.jumpToPage(0);
                        } else {
                          controller.nextPage(
                              duration: Duration(microseconds: 20),
                              curve: Curves.easeOut);
                        }
                      }),
                  items: images.map((i) {
                    return Builder(builder: (BuildContext context) {
                      return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 5.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.of(context)
                                  .push(MaterialPageRoute(builder: (context) {
                                return PhotographerPortfolioMobile(
                                  images: images,
                                );
                              }));
                            },
                            child: CachedNetworkImage(
                              imageUrl: i.file!,
                              useOldImageOnUrlChange: true,
                              width: MediaQuery.of(context).size.width,
                              placeholder: (context, url) => Center(
                                child: Shimmer.fromColors(
                                  baseColor: Colors.grey,
                                  highlightColor: Colors.black,
                                  child: Container(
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
                            ),
                          ));
                    });
                  }).toList()),
              if (images.length > 1)
                Container(
                  padding: const EdgeInsets.only(
                    top: 10,
                  ),
                  child: SmoothPageIndicator(
                      controller: controller,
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
          );
  }
}
