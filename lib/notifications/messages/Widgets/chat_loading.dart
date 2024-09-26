import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:shimmer/shimmer.dart';

Widget shimmerMessages = ListView.builder(
    itemCount: 7,
    itemBuilder: (context, index) {
      return Shimmer.fromColors(
        baseColor: Colors.grey,
        highlightColor: const Color(0xff3A3B3B),
        direction: ShimmerDirection.ttb,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Align(
            alignment:
                index % 2 == 0 ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.7,
              ),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ColorConsts.kBackgroundColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 8,
                    color: ColorConsts.kCardsColor,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 8,
                    color: ColorConsts.kCardsColor,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 40,
                    height: 8,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
