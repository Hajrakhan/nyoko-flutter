import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';

Widget imageSliderPP(int id) {
  return CarouselSlider(
    options: CarouselOptions(
      height: 250.0,
      autoPlay: true,
      autoPlayInterval: const Duration(seconds: 6),
      autoPlayAnimationDuration: Duration(milliseconds: 500),
      autoPlayCurve: Curves.fastOutSlowIn,
      enlargeCenterPage: true,
      scrollDirection: Axis.horizontal,
    ),
    items: [1, 2, 3, 4, 5].map((i) {
      return Builder(
        builder: (BuildContext context) {
          return Container(
            width: MediaQuery.of(context).size.width,
            margin: const EdgeInsets.symmetric(horizontal: 5.0),
            decoration: const BoxDecoration(
                color: Colors.amber,
                borderRadius: BorderRadius.all(Radius.circular(10))),
          );
        },
      );
    }).toList(),
  );
}
