import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/icons.dart';
import 'package:qap/Utils/consts/routes.dart';
import 'package:qap/models/my-submissions.dart';
import 'package:qap/models/portfolio-images.dart';
import 'package:qap/not-used-screen/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:qap/screens/settings/profile/controller/user-profile-controller.dart';
import 'package:qap/screens/user-profile/user-profile.dart';
import 'package:qap/screens/user-profile/widgets/album_grid.dart';
import 'package:qap/screens/user-profile/widgets/full-view-image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:share_plus/share_plus.dart';

class UsersProfileScreen extends StatefulWidget {
  const UsersProfileScreen({super.key, required this.id});
  final String id;

  @override
  State<UsersProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UsersProfileScreen> {
  final UserProfileController userProfileController =
      Get.put(UserProfileController());

  @override
  void initState() {
    super.initState();
    userProfileController.getMapUploadsForOtherUser(widget.id);
  }

  Widget _buildLoadingState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _shimmerBox(height: 150.h),
        SizedBox(height: 24.h),
        _shimmerBox(width: 160.w, height: 18.h),
        SizedBox(height: 16.h),
        Expanded(
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 0.72,
            ),
            itemCount: 6,
            itemBuilder: (_, __) => _shimmerBox(height: 220.h),
          ),
        ),
      ],
    );
  }

  Widget _shimmerBox({double? height, double? width}) {
    return Shimmer.fromColors(
      baseColor: Colors.white.withOpacity(0.08),
      highlightColor: Colors.white.withOpacity(0.2),
      child: Container(
        height: height,
        width: width ?? double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20.r),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(SubmissionsModel profile) {
    final user = profile.submissions?.first.user;
    final submissions = profile.submissions ?? [];
    final displayName =
        "${(user?.firstName ?? '').trim()} ${(user?.lastName ?? '').trim()}"
            .trim();
    final about = (user?.about ?? '').trim();
    final metaTags = <String>[
      if ((user?.homeLocation ?? '').isNotEmpty) user!.homeLocation!,
      if ((user?.languages ?? '').isNotEmpty) user!.languages!,
      if ((user?.camera ?? '').isNotEmpty) user!.camera!,
    ];

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: Colors.white.withOpacity(0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  GoRouter.of(context).go(
                      '/${AppRoutes.userProfileRoute}/${AppRoutes.sendinviteScreen}');
                },
                child: CircleAvatar(
                  radius: 34.r,
                  backgroundColor: Colors.white.withOpacity(0.08),
                  backgroundImage: (user?.profilePhoto ?? '').isNotEmpty
                      ? CachedNetworkImageProvider(user!.profilePhoto!)
                      : null,
                  child: (user?.profilePhoto ?? '').isEmpty
                      ? Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 28.sp,
                        )
                      : null,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName.isEmpty ? user?.username ?? '' : displayName,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if ((user?.email ?? '').isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Text(
                          user!.email!,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    if (about.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: 6.h),
                        child: Text(
                          about,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContributionHighlight(int count) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: ColorConsts.blueColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.photo_library_outlined,
              color: Colors.white,
              size: 18.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({required String title, String? subtitle}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        if ((subtitle ?? '').isNotEmpty)
          Text(
            subtitle!,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.white70,
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState(
      {required IconData icon,
      required String title,
      required String subtitle}) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48.sp,
              color: Colors.white24,
            ),
            SizedBox(height: 16.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13.sp,
                color: Colors.white70,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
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
        actions: [
          IconButton(
            tooltip: "Share Profile",
            onPressed: _shareProfile,
            icon: Icon(
              Icons.share,
              color: Colors.white,
              size: 18.sp,
            ),
          ),
          IconButton(
            tooltip: "Invite",
            onPressed: () {
              GoRouter.of(context).go(
                  '/${AppRoutes.userProfileRoute}/${AppRoutes.sendinviteScreen}');
            },
            icon: Icon(
              Icons.send_outlined,
              color: Colors.white,
              size: 18.sp,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.grey.shade900,
                Colors.black,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Obx(
              () {
                final profile = userProfileController.otherUserUploads.value;
                final isLoading = userProfileController.isLoading.value &&
                    profile.submissions?.first.user == null;
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: isLoading
                      ? _buildLoadingState()
                      : _buildProfileBody(profile),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileBody(SubmissionsModel profile) {
    final submissions = profile.submissions ?? [];
    final hasData = profile.submissions?.first.user != null;

    if (!hasData) {
      return _buildEmptyState(
        icon: Icons.hourglass_empty,
        title: "Profile unavailable",
        subtitle: "We couldn't load the details for this creator yet.",
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildProfileHeader(profile),
        SizedBox(height: 24.h),
        _buildSectionHeader(
          title: "Map Submissions",
          subtitle: "${submissions.length} uploads",
        ),
        SizedBox(height: 12.h),
        Expanded(
          child: submissions.isEmpty
              ? _buildEmptyState(
                  icon: Icons.map_outlined,
                  title: "No map submissions yet",
                  subtitle:
                      "Once this creator starts contributing, their work will appear here.",
                )
              : AlbumGrid(submissionList: submissions, showUploadButton: false),
        ),
      ],
    );
  }

  Future<void> _shareProfile() async {
    try {
      // Generate the profile URL
      final baseUrl = kIsWeb ? Uri.base.origin : 'https://qap.qa';
      final profileUrl = '$baseUrl/feed/users-profile/${widget.id}';

      final box = context.findRenderObject() as RenderBox?;

      final result = await Share.shareUri(
        Uri.parse(profileUrl),
        sharePositionOrigin:
            box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      );

      if (result.status == ShareResultStatus.success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile link shared successfully'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share profile: $e'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }
}

class AlbumGrid1 extends StatelessWidget {
  final List<MySubmissionList> submissionList;
  const AlbumGrid1({super.key, required this.submissionList});

  @override
  Widget build(BuildContext context) {
    final portfolioImages =
        submissionList.map((e) => PortfolioImage(file: e.file.file)).toList();

    return MasonryGridView.builder(
      padding: EdgeInsets.only(bottom: 32.h),
      gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
      ),
      itemCount: submissionList.length,
      mainAxisSpacing: 14.h,
      crossAxisSpacing: 14.w,
      itemBuilder: (context, index) {
        final submission = submissionList[index];
        return _SubmissionTile(
          submission: submission,
          index: index,
          images: portfolioImages,
        );
      },
    );
  }
}

class _SubmissionTile extends StatelessWidget {
  final MySubmissionList submission;
  final int index;
  final List<PortfolioImage> images;

  const _SubmissionTile({
    required this.submission,
    required this.index,
    required this.images,
  });

  @override
  Widget build(BuildContext context) {
    final tileHeight = index.isEven ? 230.h : 280.h;
    final imageUrl = submission.file.file;
    final address = submission.locationName ?? 'Unknown location';
    final statusLabel =
        submission.status.isEmpty ? 'Pending' : submission.status;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PhotographerPortfolioImageView(
              currentIndex: index,
              images: images,
            ),
          ),
        );
      },
      child: Container(
        height: tileHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 12.r,
              offset: Offset(0, 6.h),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18.r),
          child: Stack(
            children: [
              Positioned.fill(
                child: imageUrl.isEmpty
                    ? Container(
                        color: Colors.grey[850],
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: Colors.white24,
                          size: 32.sp,
                        ),
                      )
                    : CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        placeholder: (context, url) => Container(
                          color: Colors.grey[850],
                          alignment: Alignment.center,
                          child: SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.w,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white24,
                              ),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey[850],
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: Colors.white24,
                            size: 32.sp,
                          ),
                        ),
                      ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.05),
                        Colors.black.withOpacity(0.7),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12.h,
                left: 12.w,
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                    ),
                  ),
                  child: Text(
                    statusLabel.toUpperCase(),
                    style: TextStyle(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 14.w,
                right: 14.w,
                bottom: 14.h,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row(
                    //   children: [
                    //     Icon(
                    //       Icons.location_on,
                    //       size: 14.sp,
                    //       color: Colors.white,
                    //     ),
                    //     SizedBox(width: 4.w),
                    //     Expanded(
                    //       child: Text(
                    //         address,
                    //         maxLines: 2,
                    //         overflow: TextOverflow.ellipsis,
                    //         style: TextStyle(
                    //           color: Colors.white,
                    //           fontWeight: FontWeight.w600,
                    //           fontSize: 13.sp,
                    //         ),
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    // SizedBox(height: 6.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        "ID #${submission.id}",
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
