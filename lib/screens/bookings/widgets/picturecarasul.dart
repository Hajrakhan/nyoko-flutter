import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:shimmer/shimmer.dart';

Widget imageSliderPP(
    int id, BuildContext context, Future<PhotographerFullProfile> portfolio) {
  return FutureBuilder<PhotographerFullProfile>(
    future: portfolio,
    builder: (context, snapshot) {
      if (snapshot.hasData) {
        return CarouselSlider(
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
          items: snapshot.data?.portfolioImages?.map((i) {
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
                      //show image in full screen using hero animation in a dialog
                      showDialog(
                          context: context,
                          barrierColor: ColorConsts.kBackgroundColor,
                          builder: (BuildContext context) {
                            return Dialog(
                              elevation: 50,
                              backgroundColor: Colors.transparent,
                              child: Stack(
                                children: [
                                  Hero(
                                    tag: i.file ?? '',
                                    child: Container(
                                      width: MediaQuery.of(context).size.width,
                                      decoration: BoxDecoration(
                                        color: Colors.transparent,
                                        shape: BoxShape.rectangle,
                                        borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(10),
                                            topRight: Radius.circular(10)),
                                        image: DecorationImage(
                                          image: NetworkImage(i.file ?? ''),
                                          fit: BoxFit.fitWidth,
                                          onError: (exception, stackTrace) {
                                            //retr
                                          },
                                          opacity: 0.9,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: IconButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      icon: const Icon(
                                        Icons.close,
                                        color: ColorConsts.kBodyTextColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          });
                    },
                    child: Hero(
                      tag: i.file ?? '',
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
                  ),
                );
              },
            );
          }).toList(),
        );
      } else if (snapshot.hasError) {
        return const Text('Error');
      }
      return Center(
        child: Shimmer.fromColors(
          baseColor: Colors.grey,
          highlightColor: Colors.black,
          child: Container(
            height: 300,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(10)),
              color: Colors.grey,
            ),
          ),
        ),
      );
    },
  );
}
