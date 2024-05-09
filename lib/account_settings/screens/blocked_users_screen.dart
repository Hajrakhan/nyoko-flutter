import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/account_settings/account_setting_controller.dart';
import 'package:nyoko/account_settings/blocked_user_controller.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:provider/provider.dart';

class BlockedUsersScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    BlockedUserController accountController = Get.put(BlockedUserController());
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
            child: Obx(
              () => Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    'Blocked Accounts',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 20),
                  Consumer<UserP>(builder: (context, UserP user, child) {
                    if (user.isLoading == true) {
                      return const SizedBox();
                    } else {
                      if (user.blockedUsers.isEmpty) {
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 20),
                          width: double.infinity,
                          height: 200,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 20,
                              ),
                              Text('No Account Found',
                                  style: TextStyle(
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w600,
                                      fontSize: 18)),
                              SizedBox(
                                height: 10,
                              ),
                              Text("You don't have any blocked accounts",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: ColorConsts.kBodyTextColor,
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w400,
                                      fontSize: 14)),
                            ],
                          ),
                        );
                      } else {
                        return Column(
                          children: [
                            for (var i = 0; i < user.blockedUsers.length; i++)
                              Container(
                                margin: EdgeInsets.symmetric(vertical: 12),
                                child: Row(
                                  children: [
                                    ClipOval(
                                      child: CachedNetworkImage(
                                        imageUrl:
                                            '${user.blockedUsers[i].blockedUser!.profilePhoto}',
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
                                            Icon(Icons.error),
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
                                          user.blockedUsers[i].blockedUser!
                                              .username!,
                                          style: const TextStyle(
                                              color: ColorConsts.kTextColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          "${user.blockedUsers[i].blockedUser!.firstName!} ${user.blockedUsers[i].blockedUser!.lastName!}",
                                          style: const TextStyle(
                                            color: ColorConsts.kBodyTextColor,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Expanded(
                                      child: Container(
                                        alignment: Alignment.centerRight,
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.3,
                                        child: TextButton(
                                          onPressed: () async {
                                            await UserData()
                                                .unblockUser(user
                                                    .blockedUsers[i]
                                                    .blockedUser!
                                                    .id!)
                                                .then((value) {
                                              if (value == 200) {
                                                accountController
                                                    .getBlockedUsers();
                                              }
                                            });
                                          },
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
                                          child: const Text(
                                            'Unblock',
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                          ],
                        );
                      }
                    }
                  }),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ));
  }
}
