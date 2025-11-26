import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:go_router/go_router.dart';
import 'package:qpc/Utils/consts/icons.dart';
import 'package:qpc/Utils/consts/routes.dart';
import 'package:qpc/not-used-screen/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:qpc/models/my-submissions.dart';
import 'package:qpc/models/portfolio-images.dart';
import 'package:qpc/screens/settings/profile/controller/user-profile-controller.dart';

class UsersProfileScreen extends StatefulWidget {
  const UsersProfileScreen({super.key, required this.id});
  final String id;
  @override
  State<UsersProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UsersProfileScreen> {
  UserProfileController userProfileController =
      Get.put(UserProfileController());

  @override
  void initState() {
    userProfileController.getMapUploadsForOtherUser(widget.id);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: SizedBox(
          width: 80.w,
          child: Image.asset(
            AppIcons.appLogo,
            fit: BoxFit.contain,
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [],
      ),
      backgroundColor: Colors.black,
      body: Padding(
        padding: EdgeInsets.only(
          top: 10.h,
          left: 12.w,
          right: 12.w,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(() => userProfileController.isLoading.value == false
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                          onTap: () {
                            GoRouter.of(context).go(
                                '/${AppRoutes.userProfileRoute}/${AppRoutes.sendinviteScreen}');
                          },
                          child: CircleAvatar(
                            radius: 30.r,
                            backgroundImage: userProfileController
                                            .otherUserUploads
                                            .value
                                            .user
                                            ?.profilePhoto !=
                                        null &&
                                    userProfileController.otherUserUploads.value
                                            .user?.profilePhoto !=
                                        ""
                                ? NetworkImage(userProfileController
                                        .otherUserUploads
                                        .value
                                        .user
                                        ?.profilePhoto! ??
                                    "")
                                : null,
                            backgroundColor: Colors.grey[800],
                            child: (userProfileController.otherUserUploads.value
                                            .user?.profilePhoto ==
                                        null ||
                                    userProfileController.otherUserUploads.value
                                            .user?.profilePhoto ==
                                        "")
                                ? Icon(Icons.person,
                                    color: Colors.white, size: 30.sp)
                                : null,
                          )),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${userProfileController.otherUserUploads.value.user?.firstName ?? ""} ${userProfileController.otherUserUploads.value.user?.lastName ?? ""}"
                                  .capitalize!,
                              style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                            if (userProfileController
                                    .otherUserUploads.value.user?.about !=
                                "")
                              Padding(
                                  padding: EdgeInsets.symmetric(vertical: 2.h),
                                  child: Text(
                                    userProfileController.otherUserUploads.value
                                            .user?.about ??
                                        "",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 11.sp),
                                  )),
                            SizedBox(height: 4.h),
                          ],
                        ),
                      ),
                    ],
                  )
                : SizedBox()),
            SizedBox(height: 24.h),
            Obx(() => userProfileController.isLoading.value == false &&
                    (userProfileController.otherUserUploads.value.submissions !=
                            null &&
                        userProfileController
                            .otherUserUploads.value.submissions!.isNotEmpty)
                ? Padding(
                    padding: EdgeInsets.only(left: 4.w, bottom: 12.h),
                    child: Text(
                      'Map Submissions',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  )
                : SizedBox()),
            Obx(
              () => Expanded(
                child: AlbumGrid(
                    submissionList: userProfileController
                            .otherUserUploads.value.submissions ??
                        []),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class AlbumGrid extends StatelessWidget {
  final List<MySubmissionList> submissionList;
  const AlbumGrid({super.key, required this.submissionList});

  @override
  Widget build(BuildContext context) {
    if (submissionList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.map_outlined,
              size: 64.sp,
              color: Colors.grey[600],
            ),
            SizedBox(height: 16.h),
            Text(
              'No map submissions yet',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.grey[400],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return MasonryGridView.builder(
      shrinkWrap: true,
      gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
      ),
      itemCount: submissionList.length,
      mainAxisSpacing: 10.h,
      crossAxisSpacing: 10.w,
      itemBuilder: (context, index) {
        final album = submissionList[index];

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => PhotographerPortfolioImageView(
                      currentIndex: index,
                      images: submissionList
                          .map((e) => PortfolioImage(file: e.file.file))
                          .toList(),
                    )));
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 8.r,
                  offset: Offset(0, 2.h),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: album.file.file.isEmpty
                  ? Container(
                      height: 150.h,
                      color: Colors.grey[800],
                      child: Icon(
                        Icons.broken_image,
                        color: Colors.grey[600],
                        size: 40.sp,
                      ),
                    )
                  : CachedNetworkImage(
                      imageUrl: album.file.file,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      placeholder: (context, url) => Container(
                        height: 150.h,
                        color: Colors.grey[800],
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2.w,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.grey[600]!),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 150.h,
                        color: Colors.grey[800],
                        child: Icon(
                          Icons.broken_image,
                          color: Colors.grey[600],
                          size: 40.sp,
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
