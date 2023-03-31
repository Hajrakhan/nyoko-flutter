import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:nyoko/models/portfolio.dart';
import 'package:nyoko/providers/photographer.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

Widget imageSliderPP(int id, BuildContext context) {
  Future<List<PortfolioModel>> portfolio =
      Provider.of<PhotographerProfilrProvider>(context, listen: false)
          .getPhotographerPortfolio(id);

  return FutureBuilder<List<PortfolioModel>>(
    future: portfolio,
    builder: (context, snapshot) {
      if (snapshot.hasData) {
        return CarouselSlider(
          options: CarouselOptions(
            aspectRatio: 2.0,
            animateToClosest: false,
            height: 200.0,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 15),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            autoPlayCurve: Curves.fastOutSlowIn,
            enlargeCenterPage: true,
            scrollDirection: Axis.horizontal,
          ),
          items: snapshot.data!.map((i) {
            return Builder(
              builder: (BuildContext context) {
                return Container(
                  width: MediaQuery.of(context).size.width,
                  margin: const EdgeInsets.symmetric(horizontal: 5.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: i.file,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Center(
                      child: Shimmer.fromColors(
                        baseColor: Colors.grey,
                        highlightColor: Colors.black,
                        child: Container(
                          height: 200,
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
          child: Icon(
            Icons.image,
            size: 50,
          ),
        ),
      );
    },
  );
}
