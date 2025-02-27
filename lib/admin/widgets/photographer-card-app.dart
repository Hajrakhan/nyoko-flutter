import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/models/user.dart';

class PhotographerCardAdminApp extends StatelessWidget {
  PhotographerCardAdminApp({
    super.key,
    this.user,
  });

  UserModel? user;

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
                child: user!.coverPhoto == null
                    ? const SizedBox()
                    : imageLoader(user!.coverPhoto!)),
          ),

          Positioned(
            bottom: 5,
            left: 0,
            child: Row(
              children: [
                if (user!.profilePhoto == null)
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
                        image: user!.profilePhoto != null
                            ? imageLoaderProvider(
                                user!.profilePhoto!,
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
                    '${'${user!.firstName}'.capitalize} ${'${user!.lastName}'.capitalize}',
                    style: AppStyles.smallBodySemiBold(ColorConsts.kTextColor)),
                const SizedBox(
                  height: 4,
                ),
                // Row(
                //   children: [
                //     Text(
                //         CommonFunctions.formatPrice(
                //           '${user!.minPrice}',
                //         ),
                //         style: AppStyles.h10SemiBold())
                //   ],
                // ),
              ],
            ),
          ),
          //bottom right corner for rating
          // Positioned(
          //   bottom: 20,
          //   right: 10,
          //   child: Row(
          //     children: [
          //       Text(user!.rating!.toStringAsFixed(1) ?? '0.0',
          //           style: AppStyles.h10(
          //               color: ColorConsts.kHeadingsAndLogosColor)),
          //       const SizedBox(
          //         width: 5,
          //       ),
          //       const Icon(
          //         Icons.star_outlined,
          //         color: Color(0xffFF9500),
          //         size: 20,
          //       ),
          //     ],
          //   ),
          // ),
        ],
      ),
    );
  }
}
