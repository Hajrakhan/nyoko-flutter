import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:shimmer/shimmer.dart';

Widget shimmerEffect(context, double height) => Scaffold(
      backgroundColor: ColorConsts.kBackgroundColor,
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            children: [
              Shimmer.fromColors(
                baseColor: Colors.grey,
                highlightColor: Colors.white,
                child: Container(
                  height: height,
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: ColorConsts.kCardsColor,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Shimmer.fromColors(
                baseColor: Colors.grey,
                highlightColor: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      height: 100,
                      width: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: ColorConsts.kCardsColor,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 200,
                          height: 20,
                          color: ColorConsts.kCardsColor,
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: 200,
                          height: 14,
                          color: ColorConsts.kCardsColor,
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: 200,
                          height: 14,
                          color: ColorConsts.kCardsColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Shimmer.fromColors(
                baseColor: Colors.grey,
                highlightColor: Colors.white,
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 15,
                      color: ColorConsts.kCardsColor,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      height: 15,
                      color: ColorConsts.kCardsColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Shimmer.fromColors(
                baseColor: Colors.grey,
                highlightColor: Colors.white,
                child: Container(
                  width: double.infinity,
                  height: 20,
                  color: ColorConsts.kCardsColor,
                ),
              )
            ],
          ),
        ),
      ),
    );
