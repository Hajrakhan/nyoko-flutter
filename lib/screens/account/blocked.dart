import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/account/widgets/inputfeild.dart';
import 'package:nyoko/screens/chat/widgets/reusedWidgets.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class BlockedUsers extends StatefulWidget {
  static const routeName = 'Blocked-users';
  const BlockedUsers({super.key});

  @override
  State<BlockedUsers> createState() => _ChangeUsernameState();
}

class _ChangeUsernameState extends State<BlockedUsers> {
  int currentIndex = 0;
  bool showPassword = false;

  String? error;
  bool? isError;

  @override
  void initState() {
    Provider.of<UserP>(context, listen: false).getBlockedUsers();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: backButton(context),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Blocked Accounts',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              error != null
                  ? Container(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InfoWidget(
                        content: error!,
                        type: isError == true ? 'error' : 'success',
                      ),
                    )
                  : const SizedBox.shrink(),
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
                          Text('No Accounts found!',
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
                    return Container(
                        height: MediaQuery.of(context).size.height * 0.9,
                        width: MediaQuery.of(context).size.width,
                        child: ListView.builder(
                            itemCount: user.blockedUsers!.length,
                            itemBuilder: (context, i) {
                              return Container(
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
                                                Provider.of<UserP>(context,
                                                        listen: false)
                                                    .getBlockedUsers();
                                                setState(() {});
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
                              );
                            }));
                  }
                }
              }),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
