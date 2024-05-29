import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/search/controller/home_controller.dart';
import 'package:nyoko/search/models/searchedUser.dart';
import 'package:shimmer/shimmer.dart';

class UserCard extends StatelessWidget {
  UserCard({super.key, this.user, this.onBookmark
      // this.coverPhoto,
      // this.name,
      // this.onBookmark,
      // this.onPressed,
      // this.price,
      // this.profilePhoto,
      // this.rating,
      // this.isBookMarked
      });
  // String? profilePhoto;
  // String? coverPhoto;
  // String? name;
  // String? price;
  // String? rating;
  // Function()? onPressed;
  Function()? onBookmark;
  SearchedUserModel? user;

  // bool? isBookMarked;

  HomeController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 290,
      color: ColorConsts.kBackgroundColor,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Stack(
        children: [
          //image
          Positioned(
            left: 0,
            top: 0,
            child: Container(
                height: 228,
                margin: const EdgeInsets.only(bottom: 20),
                width: MediaQuery.of(context).size.width * 0.9,
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(AlignmentConstants.borderRadius),
                  gradient: LinearGradient(
                    begin: Alignment.bottomRight,
                    colors: [
                      Colors.black.withOpacity(.8),
                      Colors.black.withOpacity(.2),
                    ],
                  ),
                ),
                child: CachedNetworkImage(
                  imageUrl: user!.photographer!.coverPhoto!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Center(
                    child: Shimmer.fromColors(
                      baseColor: Colors.black,
                      highlightColor: Colors.grey,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        height: 200,
                      ),
                    ),
                  ),
                  errorWidget: (context, s, url) => Center(
                    child: Shimmer.fromColors(
                      baseColor: Colors.black,
                      highlightColor: Colors.grey,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        height: 200,
                      ),
                    ),
                  ),
                )),
          ),
          //bookmark sign
          Positioned(
            top: 10,
            right: 10,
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
          //profile picture
          Positioned(
            bottom: 5,
            left: 0,
            child: Row(
              children: [
                Container(
                  height: 84,
                  width: 84,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(42),
                    border: Border.all(
                      color: ColorConsts.kCardsColor,
                      width: 1,
                    ),
                    image: DecorationImage(
                      image: user!.photographer!.profilePhoto != null
                          ? CachedNetworkImageProvider(
                              user!.photographer!.profilePhoto ?? '',
                            )
                          : const CachedNetworkImageProvider(
                              'https://picsum.photos/250?image=9',
                            ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
          ),
          //name
          Positioned(
            bottom: 12,
            left: 95,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    '${'${user!.photographer!.firstName}'.capitalize} ${'${user!.photographer!.lastName}'.capitalize}',
                    style: AppStyles.smallBodySemiBold(ColorConsts.kTextColor)),
                const SizedBox(
                  height: 4,
                ),
                Row(
                  children: [
                    Text(
                        CommonFunctions.formatPrice(
                          '${user!.minPrice}',
                        ),
                        style: AppStyles.captionSemiBold())
                  ],
                ),
              ],
            ),
          ),
          //bottom right corner for rating
          Positioned(
            bottom: 20,
            right: 10,
            child: Row(
              children: [
                Text(
                    //total rating and avrage rating
                    user!.rating.toString() ?? '0.0',
                    style: AppStyles.caption(
                        color: ColorConsts.kHeadingsAndLogosColor)),
                const SizedBox(
                  width: 5,
                ),
                const Icon(
                  Icons.star_border_outlined,
                  color: Color(0xffFF9500),
                  size: 20,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
