import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:shimmer/shimmer.dart';

class BlockedUsersScreen extends GetView {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          leading: backButton(context),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(
                bottom: 20,
                left: AlignmentConstants.horizontalPadding,
                right: AlignmentConstants.horizontalPadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                blockedUsersWidget(context, false)
              ],
            ),
          ),
        ));
  }
}

Widget blockedUsersWidget(context, isWeb) {
  AccountController accountController = Get.put(AccountController());
  accountController.getBlockedUsers();
  return Obx(
    () => Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        accountController.error.value != ""
            ? Container(
                padding: const EdgeInsets.only(bottom: 10),
                child: InfoWidget(
                  content: accountController.error.value!,
                  type: accountController.isError.value == true
                      ? AppString.error
                      : AppString.success,
                ),
              )
            : const SizedBox.shrink(),
        isWeb
            ? WebReusedWidgets.headingWidget(AppString.blockedAccountHeading)
            : ReusedWidgets.headingWidget(AppString.blockedAccountHeading),
        SizedBox(height: isWeb ? 30 : 20),
        accountController.isLoading.value == true
            ? ShimmerLoading()
            : accountController.blockedUsers.isEmpty
                ? notFound(isWeb)
                : Column(
                    children: [
                      for (var i = 0;
                          i < accountController.blockedUsers.length;
                          i++)
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              ClipOval(
                                child: CachedNetworkImage(
                                  imageUrl:
                                      '${accountController.blockedUsers[i].blockedUser!.profilePhoto}',
                                  imageBuilder: (context, imageProvider) =>
                                      Container(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        image: DecorationImage(
                                          image: imageProvider,
                                          fit: BoxFit.cover,
                                        )),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                  fit: BoxFit.cover,
                                  width: 60,
                                  height: 60,
                                ),
                              ),
                              const SizedBox(
                                width: 20,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      accountController.blockedUsers[i]
                                          .blockedUser!.username!,
                                      style: AppStyles.smallBodySemiBold(
                                          ColorConsts.kTextColor)),
                                  SizedBox(
                                    width: 130,
                                    child: Text(
                                        "${accountController.blockedUsers[i].blockedUser!.firstName!} ${accountController.blockedUsers[i].blockedUser!.lastName!}",
                                        overflow: TextOverflow.ellipsis,
                                        style: AppStyles.smallBody(
                                          ColorConsts.kBodyTextColor,
                                        )),
                                  )
                                ],
                              ),
                              Expanded(
                                child: Container(
                                  alignment: Alignment.centerRight,
                                  width:
                                      MediaQuery.of(context).size.width * 0.3,
                                  child: TextButton(
                                    onPressed: () =>
                                        accountController.unBlockAccount(
                                            accountController.blockedUsers[i]
                                                .blockedUser!.id!,
                                            i,
                                            context),
                                    style: ButtonStyle(
                                      backgroundColor:
                                          MaterialStateProperty.all(ColorConsts
                                              .kHeadingsAndLogosColor),
                                      shape: MaterialStateProperty.all<
                                          RoundedRectangleBorder>(
                                        RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(7),
                                        ),
                                      ),
                                      padding: MaterialStateProperty.all(
                                        const EdgeInsets.symmetric(
                                            vertical: 0, horizontal: 15),
                                      ),
                                    ),
                                    child: Text('Unblock',
                                        style: AppStyles.smallBodySemiBold(
                                          Colors.black,
                                        )),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                    ],
                  ),
        AlignmentConstants().bottomPaddingConst(context)
      ],
    ),
  );
}

Widget notFound(isWeb) => Container(
      margin: EdgeInsets.symmetric(vertical: isWeb ? 0 : 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      width: double.infinity,
      height: isWeb ? 150 : 200,
      decoration: BoxDecoration(
        color: isWeb ? ColorConsts.kCardsColor : Colors.black,
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(
            height: 20,
          ),
          Text(AppString.noAccountsFound,
              style: AppStyles.bodySemiBold(
                color: ColorConsts.kHeadingsAndLogosColor,
              )),
          const SizedBox(
            height: 10,
          ),
          Text(AppString.noBlockAccounts,
              textAlign: TextAlign.center,
              style: AppStyles.smallBody(ColorConsts.kBodyTextColor)),
        ],
      ),
    );

ShimmerLoading() => Shimmer.fromColors(
    baseColor: ColorConsts.kCardsColor,
    highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
    direction: ShimmerDirection.ltr,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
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
                      width: 20,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 20,
                            width: 60,
                            margin: const EdgeInsets.only(bottom: 5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                  AlignmentConstants.borderRadius),
                              color: ColorConsts.kCardsColor.withOpacity(0.5),
                            ),
                          ),
                          Container(
                            height: 20,
                            width: 90,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                  AlignmentConstants.borderRadius),
                              color: ColorConsts.kCardsColor.withOpacity(0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      alignment: Alignment.centerRight,
                      height: 40,
                      width: 110,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                            AlignmentConstants.borderRadius),
                        color:
                            ColorConsts.kHeadingsAndLogosColor.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              )
          ],
        ),
        const SizedBox(height: 20),
      ],
    ));
