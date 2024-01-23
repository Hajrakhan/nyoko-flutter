import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:shimmer/shimmer.dart';

import '../../../Utils/consts/consts.dart';

Widget smallHeading(String text) {
  return Text(
    text,
    //captaize the text

    style: const TextStyle(
      fontFamily: kFontFamily,
      fontSize: 12,
      color: ColorConsts.kBodyTextColor,
      textBaseline: TextBaseline.alphabetic,
      fontWeight: FontWeight.w600,
    ),
  );
}

Widget topCard({String? profilePicture, String? name, String? name2}) =>
    Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: CachedNetworkImageProvider(profilePicture!),
          ),
          const SizedBox(width: 11),
          Flexible(
            fit: FlexFit.loose,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  maxLines: 3,
                  textHeightBehavior: const TextHeightBehavior(
                    applyHeightToFirstAscent: false,
                    applyHeightToLastDescent: false,
                  ),
                  text: TextSpan(
                    //package name
                    text: name,

                    children: [
                      const TextSpan(
                        text: ' photoshoot with ',
                        style: TextStyle(
                          fontFamily: kFontFamily,
                          fontSize: 18,
                          height: 1.2,
                          color: ColorConsts.kBodyTextColor,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      TextSpan(
                        text: name2,
                        style: const TextStyle(
                          fontFamily: kFontFamily,
                          fontSize: 18,
                          height: 1.2,
                          color: ColorConsts.kHeadingsAndLogosColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    style: const TextStyle(
                      fontFamily: kFontFamily,
                      fontSize: 18,
                      height: 1.2,
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );

Widget dateTimeDurationCard(context,
    {String? date, String? time, String? duration}) {
  return Column(
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 27, bottom: 27),
        child: smallHeading('DATE, TIME & DURATION'),
      ),
      SizedBox(
        width: MediaQuery.of(context).size.width,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              height: 80,
              width: MediaQuery.of(context).size.width * 0.25,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: ColorConsts.kCardsColor,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    //like Fab 6
                    date!,
                    style: const TextStyle(
                      fontFamily: kFontFamily,
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              height: 80,
              width: MediaQuery.of(context).size.width * 0.25,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: ColorConsts.kCardsColor,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.access_time_outlined,
                    size: 16,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    //time
                    time!,
                    style: const TextStyle(
                      fontFamily: kFontFamily,
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: MediaQuery.of(context).size.width * 0.25,
              height: 80,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: ColorConsts.kCardsColor,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.timelapse_outlined,
                    size: 16,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    duration!,
                    style: const TextStyle(
                      fontFamily: kFontFamily,
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

Widget uploadButtonShimmer(context) => Shimmer.fromColors(
      baseColor: Colors.grey.withOpacity(0.5),
      highlightColor: Colors.grey.withOpacity(0.3),
      child: Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: ColorConsts.kCardsColor,
        ),
      ),
    );

Widget userViewPhotosShimmer(context) => Shimmer.fromColors(
      baseColor: Colors.grey.withOpacity(0.5),
      highlightColor: Colors.grey.withOpacity(0.3),
      child: Row(
        children: [
          Container(
            height: 50,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: ColorConsts.kCardsColor,
            ),
            width: MediaQuery.of(context).size.width * 0.41,
          ),
          Container(
            height: 50,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: ColorConsts.kCardsColor,
            ),
            width: MediaQuery.of(context).size.width * 0.41,
          ),
        ],
      ),
    );

Widget reviewLazyLoadin() => Shimmer.fromColors(
    baseColor: Colors.grey.withOpacity(0.5),
    highlightColor: Colors.grey.withOpacity(0.3),
    child: Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AlignmentConstants.paddingInsideCards, vertical: 18),
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        border: Border.all(color: ColorConsts.kCardsColor, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      constraints: const BoxConstraints(minHeight: 100),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: ColorConsts.kCardsColor,
                    child: Icon(
                      Icons.person,
                      color: Colors.black,
                      size: 25,
                    ),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  SizedBox(
                    width: 150,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          '',
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Text(
                          "",
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w400,
                            color: ColorConsts.darkGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(
                    Icons.star_rounded,
                    color: ColorConsts.kPendingButtonColor,
                  ),
                  SizedBox(
                    width: 5,
                  ),
                  Text(
                    "",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: ColorConsts.kBodyTextColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(
            height: 26,
          ),
        ],
      ),
    ));
