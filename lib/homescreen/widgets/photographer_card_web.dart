import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';

class PhotographerCardWeb extends StatelessWidget {
  PhotographerCardWeb({super.key, this.user, this.onBookmark});
  Function()? onBookmark;
  SearchedUserModel? user;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConsts.kBackgroundColor,
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
      ),
      child: Stack(
        children: [
          // Cover Image
          Positioned.fill(
            bottom: 48,
            child: ClipRRect(
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
                child: user!.photographer!.coverPhoto == null
                    ? const SizedBox()
                    : imageLoader(user!.photographer!.coverPhoto!)),
          ),
          // Circular Photographer Image
          Positioned(
            left: 10.0,
            bottom: 0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 35.0,
                  backgroundImage: NetworkImage(
                    user!.photographer!
                        .profilePhoto!, // Example photographer image URL
                  ),
                ),
                const SizedBox(width: 10.0),
                Container(
                  padding: EdgeInsets.only(left: 10),
                  constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.2),
                  child: FittedBox(
                      fit: BoxFit.scaleDown, // Scale down if needed
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                                '${'${user!.photographer!.firstName}'.capitalize} ${'${user!.photographer!.lastName}'.capitalize}',
                                style: WebStyles.h7bold()),
                          ),
                          Text('Portrait', style: WebStyles.h10()),
                        ],
                      )),
                ),
              ],
            ),
          ),
          // Price and Rating
          Positioned(
              right: 0.0,
              bottom: 0.0,
              child: Container(
                  constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.1),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('${user!.minPrice}',
                              style: WebStyles.h9(
                                  ColorConsts.kHeadingsAndLogosColor,
                                  letterspacing: 0.1)),
                        ),
                        Row(
                          children: [
                            Text(
                                "${user!.rating!.toStringAsFixed(1)} (${user!.reviewCount}) ",
                                style: WebStyles.h10SemiBold(
                                    color: ColorConsts.kBodyTextColor)),
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xffFF9500),
                              size: 20,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ))),
          // Favorite Icon
          Positioned(
            right: 10.0,
            top: 10.0,
            child: InkWell(
                onTap: onBookmark,
                child: user!.isBookmarked! == true
                    ? const Icon(
                        Icons.favorite,
                        size: 30,
                        weight: 0.1,
                        color: ColorConsts.kCancelButtonColor,
                      )
                    : const Icon(
                        Icons.favorite_border,
                        size: 27,
                        weight: 0.1,
                        grade: 0.1,
                        color: ColorConsts.kBodyTextColor,
                      )),
          ),
        ],
      ),
    );
  }
}
