import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/admin-app-bar.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/admin/admin-controlller.dart';
import 'package:nyoko/admin/screens/aproval-request/reused-widgets.dart';
import 'package:nyoko/models/user.dart';
import 'package:shimmer/shimmer.dart';

class AdminApprovalRequestScreenApp extends StatelessWidget {
  AdminApprovalRequestScreenApp({super.key});
  final yourScrollController = ScrollController();

  Widget build(BuildContext context) {
    AdminControlller adminControlller = Get.find();

    return Scaffold(
        resizeToAvoidBottomInset: false,
        extendBody: true,
        appBar: AdminMyAppBar(
          isWeb: false,
          title: ApprovalRequestReusedWidget().heading,
        ),
        body: Container(
            padding: const EdgeInsets.only(right: 20, left: 20, bottom: 0),
            child: SingleChildScrollView(
                child: Obx(() => Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          adminControlller.isLoading.value == true
                              ? Center(
                                  child: Shimmer.fromColors(
                                    baseColor: ColorConsts.kBackgroundColor,
                                    highlightColor: ColorConsts.kCardsColor,
                                    child: Column(
                                      children: [
                                        Container(
                                          height: 200,
                                          decoration: const BoxDecoration(
                                            color: Colors.black,
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(10),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        Container(
                                          height: 200,
                                          decoration: const BoxDecoration(
                                            color: Colors.black,
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(10),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : adminControlller
                                      .aprovalRequests.value.results!.isEmpty
                                  ? notFound()
                                  : ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: adminControlller
                                          .aprovalRequests
                                          .value
                                          .results!
                                          .length,
                                      itemBuilder: (context, index) {
                                        UserModel user = adminControlller
                                            .aprovalRequests
                                            .value
                                            .results![index]
                                            .user!;

                                        return GestureDetector(
                                          onTap: () =>
                                              ApprovalRequestReusedWidget()
                                                  .onProfileTap(
                                                      context, user.id!),
                                          child: Container(
                                            height: 290,
                                            color: ColorConsts.kBackgroundColor,
                                            margin: const EdgeInsets.symmetric(
                                                vertical: 10),
                                            child: Stack(
                                              children: [
                                                Positioned.fill(
                                                  bottom: 60,
                                                  child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              AlignmentConstants
                                                                  .borderRadius),
                                                      child: user!.coverPhoto ==
                                                              null
                                                          ? const SizedBox()
                                                          : imageLoader(user
                                                              .coverPhoto!)),
                                                ),

                                                Positioned(
                                                  bottom: 5,
                                                  left: 0,
                                                  child: Row(
                                                    children: [
                                                      if (user!.profilePhoto ==
                                                          null)
                                                        defaultUserIcon(
                                                            size: 42)
                                                      else
                                                        Container(
                                                          height: 84,
                                                          width: 84,
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        42),
                                                            border: Border.all(
                                                              color: ColorConsts
                                                                  .kCardsColor,
                                                              width: 1,
                                                            ),
                                                            image:
                                                                DecorationImage(
                                                              image: user.profilePhoto !=
                                                                      null
                                                                  ? imageLoaderProvider(
                                                                      user.profilePhoto!,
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
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                          '${'${user.firstName}'.capitalize} ${'${user.lastName}'.capitalize}',
                                                          style: AppStyles
                                                              .smallBodySemiBold(
                                                                  ColorConsts
                                                                      .kTextColor)),
                                                      const SizedBox(
                                                        height: 4,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    )
                        ])))));
  }

  Widget notFound() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
          Text('No requests found',
              style: TextStyle(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 18)),
          SizedBox(
            height: 10,
          ),
          Text("You don't have any approval requests pending",
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: ColorConsts.kBodyTextColor,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                  fontSize: 14)),
        ],
      ),
    );
  }
}
