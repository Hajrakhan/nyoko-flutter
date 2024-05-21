import 'package:badges/badges.dart' as badges;
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerBookingCard extends StatelessWidget {
  const ShimmerBookingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: ColorConsts.kCardsColor,
      highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
      direction: ShimmerDirection.ltr,
      child: badges.Badge(
        badgeStyle: const badges.BadgeStyle(
          padding: EdgeInsets.all(5),
          shape: badges.BadgeShape.square,

          badgeColor: Colors.transparent,

          // borderGradient: BadgeGradient.linear(
          // colors: [kSecondaryButtonColor, kSecondaryButtonColor]),
          borderRadius: BorderRadius.all(
              Radius.circular(AlignmentConstants.borderRadius)),
        ),
        position: badges.BadgePosition.topEnd(top: 28, end: 15),
        badgeContent: Row(
          children: [
            Container(
              height: 20,
              width: 80,
              decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
                color: ColorConsts.kCardsColor.withOpacity(0.5),
              ),
            )
          ],
        ),
        child: Container(
          width: double.infinity,
          height: 250,
          margin: const EdgeInsets.symmetric(
              vertical: AlignmentConstants.spaceBetweenCards),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: ColorConsts.kCardsColor.withOpacity(0.5),
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: ColorConsts.kCardsColor.withOpacity(0.5),
                    child: const Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 25,
                    ),
                  ),

                  const SizedBox(
                    width: 10,
                  ),
                  //name and location
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 20,
                          width: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                                AlignmentConstants.borderRadius),
                            color: ColorConsts.kCardsColor.withOpacity(0.5),
                          ),
                          padding: const EdgeInsets.only(left: 4),
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                const SizedBox(
                                  height: 2,
                                ),
                                Image.asset(
                                  'assets/icons/location.png',
                                  color: ColorConsts.kCardsColor,
                                  height: 12,
                                ),
                              ],
                            ),
                            const SizedBox(
                              width: 4,
                            ),
                            SizedBox(
                              height: 35,
                              width: MediaQuery.of(context).size.width * 0.5,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 20,
                                    width: 100,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                          AlignmentConstants.borderRadius),
                                      color: ColorConsts.kCardsColor
                                          .withOpacity(0.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 20,
              ),
              Container(
                height: 20,
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(AlignmentConstants.borderRadius),
                  color: ColorConsts.kCardsColor.withOpacity(0.5),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              //date and time in a row with icon
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.calendar_today,
                    color: ColorConsts.kBodyTextColor,
                    size: 16,
                  ),
                  const SizedBox(
                    width: 7,
                  ),
                  Container(
                    height: 20,
                    width: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                          AlignmentConstants.borderRadius),
                      color: ColorConsts.kCardsColor.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  const Icon(
                    Icons.access_time,
                    color: ColorConsts.kBodyTextColor,
                    size: 16,
                  ),
                  const SizedBox(
                    width: 7,
                  ),
                  Container(
                    height: 20,
                    width: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                          AlignmentConstants.borderRadius),
                      color: ColorConsts.kCardsColor.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              //Devider
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                // width: 300,
                height: 1,
                color: ColorConsts.kCardsColor,
              ),
              //space between approve button and price in a row
              const SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: 50,
                    width: 150,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                          AlignmentConstants.borderRadius),
                      color: ColorConsts.kCardsColor.withOpacity(0.5),
                    ),
                  ),

                  //price
                  Container(
                    height: 30,
                    width: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                          AlignmentConstants.borderRadius),
                      color: ColorConsts.kCardsColor.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
