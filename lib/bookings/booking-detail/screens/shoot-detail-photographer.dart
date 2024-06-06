import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/bookings/booking-detail/controller/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/widgets/common-widgets.dart';
import 'package:nyoko/bookings/booking-detail/widgets/reused-widgets.dart';
import 'package:nyoko/bookings/photovault/upload.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

Widget uploadPhotosButton(bookingStatus, bookingId, context) {
  PhotovaultController photovaultController = Get.find();
  return photovaultController.isLoading.value == true
      ? uploadButtonShimmer(context)
      : photovaultController.deliverables.isEmpty
          ? Text('No deliverables found', style: AppStyles.bodySemiBold())
          : SizedBox(
              width: MediaQuery.of(context).size.width,
              child: CommonWidgets.actionButton(
                  fill: false,
                  title: bookingStatus != 'Confirmed'
                      ? 'Edit Photos'
                      : 'Upload Photos',
                  icon: SvgPicture.asset(
                    'assets/icons/upload.svg',
                    height: 20,
                    fit: BoxFit.fitWidth,
                    allowDrawingOutsideViewBox: true,
                  ),
                  color: ColorConsts.kHighlightColor,
                  onPressed: () {
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: UploadManagerScreen(
                          bookingStatus: bookingStatus,
                          bookingId: int.parse(photovaultController
                              .folderName!.folder!
                              .split('/')[1]),
                          folderName:
                              photovaultController.folderName!.folder ?? '',
                        ));
                  }),
            );
}

//   if (photovault.deliverables
//       .where((element) => element.booking.id == bookingId)
//       .isEmpty) {
//     return SizedBox(
//       width: MediaQuery.of(context).size.width,
//       //show an error message
//       child: const Text(
//         'There is a error with this booking please contact support',
//         style: TextStyle(
//           fontFamily: kFontFamily,
//           fontSize: 16,
//           color: Colors.red,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   } else {
//   }
// });
