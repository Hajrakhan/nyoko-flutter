import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:qpc/Utils/consts/app_styles.dart';
import 'package:qpc/Utils/consts/color_consts.dart';
import 'package:qpc/Utils/reused-widgets/default_user_icon.dart';
import 'package:qpc/Utils/reused-widgets/infowidget.dart';
import 'package:qpc/Utils/text_consts/app_strings.dart';
import 'package:qpc/screens/settings/profile/controller/profile-controller.dart';
import 'package:qpc/screens/settings/profile/widgets/about-section.dart';
import 'package:transparent_image/transparent_image.dart';

class ProfileShow extends StatelessWidget {
  const ProfileShow({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(child: userProfile(context));
  }

  Widget userProfile(context) {
    ProfileController profileController = Get.find();
    return Obx(() => Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 16.h),
            profileController.error.value != ""
                ? Container(
                    margin: EdgeInsets.only(bottom: 16.h),
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: InfoWidget(
                      content: profileController.error.value,
                      type: profileController.isError.value == true
                          ? AppString.error
                          : AppString.success,
                    ),
                  )
                : const SizedBox.shrink(),
            // Cover Image Section
            Container(
              child: Stack(
                children: [
                  Container(
                    height: 250.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: profileController.profile.value.coverImage == "" ||
                            profileController.profile.value.coverImage == null
                        ? defaultCoverImage(height: 200.h)
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(16.r),
                            child: FadeInImage.memoryNetwork(
                              placeholder: kTransparentImage,
                              image: profileController
                                          .profile.value.coverImage ==
                                      ""
                                  ? 'https://via.placeholder.com/150'
                                  : profileController.profile.value.coverImage!,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                ],
              ),
            ),
            // Profile Info Card
            Container(
              margin: EdgeInsets.only(
                top: 20.h,
              ),
              padding: EdgeInsets.only(
                top: 20.h,
                left: 20.w,
                right: 20.w,
                bottom: 20.h,
              ),
              decoration: BoxDecoration(
                color: ColorConsts.kCardsColor,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  profileWidget(
                    phone: profileController.profile.value.phone!,
                    context: context,
                    location: profileController.profile.value.homeLocation,
                    imageUrl: profileController.profile.value.profileImage,
                    name:
                        '${profileController.profile.value.firstName} ${profileController.profile.value.lastName}',
                  ),
                  ProfileWidgets.about(profileController.profile.value.about),
                ],
              ),
            ),
            SizedBox(height: 24.h),
          ],
        ));
  }

  Widget profileWidget(
      {String? imageUrl,
      String? name,
      String? location,
      context,
      String? phone}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Profile Image with border
        Container(
          height: 100.w,
          width: 100.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: ColorConsts.kHeadingsAndLogosColor.withOpacity(0.2),
              width: 3.w,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipOval(
            child: imageUrl == null || imageUrl == ''
                ? defaultUserIcon(size: 50.w)
                : FadeInImage.memoryNetwork(
                    placeholder: kTransparentImage,
                    image: imageUrl == ''
                        ? 'https://via.placeholder.com/150'
                        : imageUrl,
                    fit: BoxFit.cover,
                  ),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name
              Text(
                name!.capitalize!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 24.sp,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w700,
                  color: ColorConsts.kHeadingsAndLogosColor,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 8.h),
              // Phone
              if (phone != null && phone.isNotEmpty)
                Row(
                  children: [
                    Icon(
                      Icons.phone_outlined,
                      size: 16.w,
                      color: ColorConsts.kBodyTextColor,
                    ),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        phone,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: kFontFamily,
                          color: ColorConsts.kBodyTextColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              // Location
              if (location != null && location.isNotEmpty && location != "")
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16.w,
                        color: ColorConsts.kBodyTextColor,
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          location,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontFamily: kFontFamily,
                            color: ColorConsts.kBodyTextColor,
                            fontWeight: FontWeight.w400,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
