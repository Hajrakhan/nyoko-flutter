import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/admin/widgets/reused-widgets.dart';
import 'package:nyoko/models/user.dart';

import '../../Utils/consts/alignment_consts.dart';

class PhotographerCard extends StatelessWidget {
  PhotographerCard({super.key, required this.userModel});
  UserModel userModel;

  @override
  Widget build(BuildContext context) {
    print(userModel);
    return Container(
      decoration: BoxDecoration(
        color: ColorConsts.kBackgroundColor,
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            bottom: 48,
            child: ClipRRect(
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
                child:
                    userModel.coverPhoto == "" || userModel.coverPhoto == null
                        ? defaultCoverImage(height: 350)
                        : imageLoader(userModel!.coverPhoto!)),
          ),
          Positioned(
            left: 10.0,
            bottom: 0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                userModel.profilePhoto == ''
                    ? defaultUserIcon(
                        size: 25, bgcolor: ColorConsts.kBackgroundColor)
                    : CircleAvatar(
                        radius: 25,
                        backgroundColor: ColorConsts.kCardsColor,
                        child: ClipOval(
                          child: imageLoader(userModel!.profilePhoto!,
                              height: 60, width: 60),
                        ),
                      ),
                const SizedBox(width: 10.0),
                Container(
                  padding: const EdgeInsets.only(left: 10),
                  constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.2),
                  child: FittedBox(
                      fit: BoxFit.scaleDown, // Scale down if needed
                      alignment: Alignment.centerLeft,
                      child: Text(
                          '${userModel.firstName!.capitalize} ${userModel!.lastName!.capitalize}',
                          style: WebStyles.h7bold())),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
