import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';

class PhotographerCardApp extends StatelessWidget {
  PhotographerCardApp({super.key, this.user, this.onBookmark});

  Function()? onBookmark;
  SearchedUserModel? user;

  HomeController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 290,
      color: ColorConsts.kBackgroundColor,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Stack(
        children: [
          Positioned.fill(
            bottom: 60,
            child: ClipRRect(
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
                child: user!.photographer!.coverPhoto == null
                    ? const SizedBox()
                    : imageLoader(user!.photographer!.coverPhoto!)),
            // Positioned(
            //   left: 0,
            //   top: 0,
            //   child: Container(
            //       height: 228,
            //       margin: const EdgeInsets.only(bottom: 20),
            //       width: MediaQuery.of(context).size.width * 0.9,
            //       decoration: BoxDecoration(
            //         borderRadius:
            //             BorderRadius.circular(AlignmentConstants.borderRadius),
            //         gradient: LinearGradient(
            //           begin: Alignment.bottomRight,
            //           colors: [
            //             Colors.black.withOpacity(.8),
            //             Colors.black.withOpacity(.2),
            //           ],
            //         ),
            //       ),
            //       child: user!.photographer!.coverPhoto == null
            //           ? const SizedBox()
            //           : imageLoader(user!.photographer!.coverPhoto!)),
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
                if (user!.photographer!.profilePhoto == null)
                  defaultUserIcon(size: 42)
                else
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
                            ? imageLoaderProvider(
                                user!.photographer!.profilePhoto!,
                              )
                            : imageLoaderProvider(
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
                        style: AppStyles.h10SemiBold())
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
                Text(user!.rating!.toStringAsFixed(1) ?? '0.0',
                    style: AppStyles.h10(
                        color: ColorConsts.kHeadingsAndLogosColor)),
                const SizedBox(
                  width: 5,
                ),
                const Icon(
                  Icons.star_outlined,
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
