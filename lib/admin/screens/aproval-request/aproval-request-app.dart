import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/admin/screens/pending-photographer-profile/photographer.dart';
import 'package:nyoko/admin/widgets/admin-app-bar.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/admin/admin-controlller.dart';
import 'package:nyoko/admin/widgets/photographer-card-app.dart';
import 'package:nyoko/admin/widgets/reused-widgets.dart';
import 'package:nyoko/models/user.dart';
import 'package:shimmer/shimmer.dart';

class AdminApprovalRequestScreenApp extends StatelessWidget {
  AdminApprovalRequestScreenApp({super.key, required this.screenName});
  final yourScrollController = ScrollController();
  String screenName;

  Widget build(BuildContext context) {
    AdminControlller adminControlller = Get.find();

    return Scaffold(
        resizeToAvoidBottomInset: false,
        extendBody: true,
        appBar: AdminMyAppBar(
          isWeb: false,
          title: ApprovalRequestReusedWidget().getHeadingString(screenName),
        ),
        body: Container(
            padding: const EdgeInsets.only(right: 20, left: 20, bottom: 0),
            child: SingleChildScrollView(
                child: Obx(() => Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          adminControlller.isLoading.value == true
                              ? ApprovalRequestReusedWidget()
                                  .photographerCardLoadinApp()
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
                                                    .onPendingProfileTap(
                                                        context, user.id!),
                                            child: PhotographerCardAdminApp(
                                              user: user,
                                            ));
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
