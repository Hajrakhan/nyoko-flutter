import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/admin-app-bar.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/admin/admin-controlller.dart';
import 'package:nyoko/admin/screens/aproval-request/reused-widgets.dart';
import 'package:nyoko/models/user.dart';
import 'package:shimmer/shimmer.dart';
import '../../../auth/widgets/web-resued-widget.dart';

class AdminApprovalRequestScreenWeb extends StatelessWidget {
  AdminApprovalRequestScreenWeb({super.key});
  final yourScrollController = ScrollController();

  Widget build(BuildContext context) {
    AdminControlller adminControlller = Get.find();

    return Scaffold(
        appBar: AdminMyAppBar(
          isWeb: true,
        ),
        body: Padding(
          padding: const EdgeInsets.only(
            top: 20,
          ),
          child: Obx(() => Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal:
                              AlignmentConstants.getHorizontalPaddingWeb(
                                  context),
                        ),
                        child: WebReusedWidgets.headingWidget(
                            ApprovalRequestReusedWidget().heading)),
                    const SizedBox(
                      height: 20,
                    ),
                    adminControlller.isLoading.value == true
                        ? Container(
                            padding: EdgeInsets.symmetric(
                                horizontal:
                                    AlignmentConstants.getHorizontalPaddingWeb(
                                        context)),
                            child: Shimmer.fromColors(
                              baseColor: ColorConsts.kBackgroundColor,
                              highlightColor: ColorConsts.kCardsColor,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      height: 200,
                                      decoration: const BoxDecoration(
                                        color: Colors.black,
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(10),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Container(
                                      height: 200,
                                      decoration: const BoxDecoration(
                                        color: Colors.black,
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(10),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Container(
                                      height: 200,
                                      decoration: const BoxDecoration(
                                        color: Colors.black,
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(10),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight:
                                  MediaQuery.of(context).size.height * 0.7,
                            ),
                            child: RawScrollbar(
                                thumbColor: ColorConsts.kCardsColor,
                                radius: const Radius.circular(20),
                                controller: yourScrollController,
                                thumbVisibility: true,
                                thickness: 10,
                                trackVisibility: true,
                                child: SingleChildScrollView(
                                  controller: yourScrollController,
                                  child: adminControlller.isLoading.value ==
                                          true
                                      ? SizedBox()
                                      : adminControlller.aprovalRequests.value
                                              .results!.isEmpty
                                          ? notFound()
                                          : GridView.builder(
                                              shrinkWrap: true,
                                              physics:
                                                  NeverScrollableScrollPhysics(),
                                              itemCount: adminControlller
                                                  .aprovalRequests
                                                  .value
                                                  .results!
                                                  .length,
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: AlignmentConstants
                                                      .getHorizontalPaddingWeb(
                                                          context)),
                                              gridDelegate:
                                                  SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: MediaQuery.of(
                                                                context)
                                                            .size
                                                            .width >
                                                        900
                                                    ? 3
                                                    : 2, // Adjust the number of items per row
                                                mainAxisSpacing: 30.0,
                                                crossAxisSpacing: 30.0,
                                                childAspectRatio: 447 /
                                                    337, // Adjust to control the card size
                                              ),
                                              itemBuilder: (context, index) {
                                                UserModel user =
                                                    adminControlller
                                                        .aprovalRequests
                                                        .value
                                                        .results![index]
                                                        .user!;
                                                return GestureDetector(
                                                    onTap: () =>
                                                        ApprovalRequestReusedWidget()
                                                            .onProfileTap(
                                                                context,
                                                                user.id!),
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: ColorConsts
                                                            .kBackgroundColor,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                                AlignmentConstants
                                                                    .borderRadius),
                                                      ),
                                                      child: Stack(
                                                        children: [
                                                          Positioned.fill(
                                                            bottom: 48,
                                                            child: ClipRRect(
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                        AlignmentConstants
                                                                            .borderRadius),
                                                                child: user.coverPhoto ==
                                                                        null
                                                                    ? const SizedBox()
                                                                    : imageLoader(
                                                                        user.coverPhoto!)),
                                                          ),
                                                          Positioned(
                                                            left: 10.0,
                                                            bottom: 0,
                                                            child: Row(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .end,
                                                              children: [
                                                                CircleAvatar(
                                                                  radius: 35.0,
                                                                  backgroundImage:
                                                                      NetworkImage(
                                                                    user.profilePhoto!, // Example photographer image URL
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                    width:
                                                                        10.0),
                                                                Container(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .only(
                                                                          left:
                                                                              10),
                                                                  constraints: BoxConstraints(
                                                                      maxWidth: MediaQuery.of(context)
                                                                              .size
                                                                              .width *
                                                                          0.2),
                                                                  child: FittedBox(
                                                                      fit: BoxFit.scaleDown, // Scale down if needed
                                                                      alignment: Alignment.centerLeft,
                                                                      child: Text('${'${user.firstName}'.capitalize} ${'${user.lastName}'.capitalize}', style: WebStyles.h7bold())),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ));
                                              }),
                                )),
                          )
                  ])),
        ));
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
