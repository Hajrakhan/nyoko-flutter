import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';

class BlockedUsersScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    AccountController accountController = Get.put(AccountController());
    accountController.getBlockedUsers();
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
                ReusedWidgets.headingWidget(AppString.blockedAccountHeading),
                const SizedBox(height: 20),
                Obx(() {
                  if (accountController.isLoading.value == true) {
                    return const SizedBox();
                  } else {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (accountController.blockedUsers.isEmpty)
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 10),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 20),
                            width: double.infinity,
                            height: 200,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(16),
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
                                    style: AppStyles.smallBody(
                                        ColorConsts.kBodyTextColor)),
                              ],
                            ),
                          ),
                        Column(
                          children: [
                            for (var i = 0;
                                i < accountController.blockedUsers.length;
                                i++)
                              Container(
                                margin:
                                    const EdgeInsets.symmetric(vertical: 12),
                                child: Row(
                                  children: [
                                    ClipOval(
                                      child: CachedNetworkImage(
                                        imageUrl:
                                            '${accountController.blockedUsers[i].blockedUser!.profilePhoto}',
                                        imageBuilder:
                                            (context, imageProvider) =>
                                                Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(12),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                            accountController.blockedUsers[i]
                                                .blockedUser!.username!,
                                            style: AppStyles.smallBodySemiBold(
                                                ColorConsts.kTextColor)),
                                        Container(
                                          width: 130,
                                          child: Text(
                                              'kahjesta not recieving emails',
                                              overflow: TextOverflow.ellipsis,
                                              // "${accountController.blockedUsers[i].blockedUser!.firstName!} ${accountController.blockedUsers[i].blockedUser!.lastName!}",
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
                                            MediaQuery.of(context).size.width *
                                                0.3,
                                        child: TextButton(
                                          onPressed: () =>
                                              accountController.unBlockAccount(
                                                  accountController
                                                      .blockedUsers[i]
                                                      .blockedUser!
                                                      .id!,
                                                  context),
                                          style: ButtonStyle(
                                            backgroundColor:
                                                MaterialStateProperty.all(
                                                    ColorConsts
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
                                              style:
                                                  AppStyles.smallBodySemiBold(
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
                        const SizedBox(height: 20),
                      ],
                    );
                  }
                }),
              ],
            ),
          ),
        ));
  }
}
