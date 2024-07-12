import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:nyoko/auth/message.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/backend/common.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/models/contactus.dart';
import 'package:nyoko/models/feedback.dart';
import 'package:nyoko/models/invite.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/notification_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/splash/splash_screen.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

class SettingController extends GetxController {
  AuthController authController = Get.find();

  bool get isLogedIn => authController.isAuth;
  bool get isPhotographer => authController.isVerifiedPhotographer();

  String termsAndConditionsUrl = 'https://nyoko.com/terms-and-conditions';
  String privacyPolicyUrl = 'https://nyoko.com/privacy-policy';

  // AuthController authController=Get.find();
  bool? isAbleToRequest(context) => ProfileController().ableToRequest;

  //contact us
  final TextEditingController emailController = TextEditingController();
  final TextEditingController fnameController = TextEditingController();
  final TextEditingController lnameController = TextEditingController();
  final TextEditingController questionController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();

  RxBool areYouPhotographer = false.obs;
  final formKey = GlobalKey<FormState>();
  bool isLoading = false;
  RxString error = "".obs;
  RxBool isError = false.obs;

  clearFeilds() {
    fnameController.text = "";
    emailController.text = "";
    lnameController.text = "";
    questionController.text = "";
    detailsController.text = "";
    isError.value = false;
    error.value = "";
    areYouPhotographer = false.obs;
  }

  contactUs(context) {
    if (emailController.text.isEmpty ||
        fnameController.text.isEmpty ||
        lnameController.text.isEmpty ||
        questionController.text.isEmpty ||
        detailsController.text.isEmpty) {
      isError.value = true;
      error.value = 'Please fill out all required fields';
      return;
    } else if (formKey.currentState!.validate()) {
      EasyLoading.show(status: 'Submitting...');
      ContactUsModel contactUsModel = ContactUsModel(
        name: '${fnameController.text} ${lnameController.text}',
        email: emailController.text,
        subject: questionController.text,
        message: detailsController.text,
      );

      CommonFunctinalities.contactUs(contactUsModel).then((value) => {
            EasyLoading.dismiss(),
            PersistentNavBarNavigator.pushNewScreen(context,
                screen: SuccessMessageScreen(
                    args: ScreenArguments(
                        message2: null,
                        title: 'Thank you',
                        message:
                            'Your message has been sent successfully. Our team will review it and get back to you as soon as possible.',
                        button: 'Back',
                        onPressed: () {
                          Navigator.of(context).pop();

                          Navigator.of(context).pop();
                        })))
          });
    }
  }

  shareFeedback(context) {
    if (fnameController.text.isEmpty ||
        lnameController.text.isEmpty ||
        questionController.text.isEmpty ||
        detailsController.text.isEmpty) {
      isError.value = true;
      error.value = 'Please fill out all required fields';
    } else {
      EasyLoading.show(status: 'Submitting...');

      if (formKey.currentState!.validate()) {
        FeedbackModel feedbackModel = FeedbackModel(
          name: '${fnameController.text} ${lnameController.text}',
          subject: questionController.text,
          message: detailsController.text,
          email: 'test@gmail.com',
        );
        CommonFunctinalities.sendFeedback(feedbackModel).then((value) => {
              if (value == 201)
                {
                  EasyLoading.dismiss(),
                  PersistentNavBarNavigator.pushNewScreen(context,
                      screen: SuccessMessageScreen(
                        args: ScreenArguments(
                            message2: null,
                            title: 'Thank you',
                            message:
                                'Your message has been sent successfully. Our team will review it and get back to you as soon as possible.',
                            button: 'Back',
                            onPressed: () {
                              Navigator.of(context).pop();
                              Navigator.of(context).pop();
                            }),
                      ))
                }
              else
                {
                  EasyLoading.dismiss(),
                  isError.value = true,
                  error.value =
                      'We are not able to share your feedback at the moment. Please try again later'
                }
            });
      }
    }
  }

  onCancel(context) {
    Navigator.of(context).pop();
  }

  inviteOther(context) {
    if (emailController.text.isNotEmpty) {
      EasyLoading.show(status: 'Inviting...');
      CommonFunctinalities.sendInvite(InviteModel(email: emailController.text))
          .then((value) => {
                if (value == 201)
                  {
                    EasyLoading.dismiss(),
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: SuccessMessageScreen(
                          args: ScreenArguments(
                              message2: null,
                              title: 'Invitation sent',
                              message: 'Invitation sent successfully.',
                              button: 'Back',
                              onPressed: () {
                                Navigator.of(context).pop();
                                Navigator.of(context).pop();
                              }),
                        ))
                  }
                else
                  {
                    EasyLoading.dismiss(),
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: SuccessMessageScreen(
                          args: ScreenArguments(
                              message2: null,
                              title: 'Invitation failed',
                              message: 'Invitation failed, please try again',
                              button: 'Try again',
                              onPressed: () {
                                Navigator.of(context).pop();
                                Navigator.of(context).pop();
                              }),
                        ))
                  }
              });
    } else {
      isError.value = true;
      error.value = 'Please fill out all required fields';
    }
  }

  Future<void> switchProfile(context) async {
    ChatControllerGetx chatControllerGetx = Get.put(ChatControllerGetx());
    EasyLoading.show(status: 'Switching');

    Profile.switchProfile().then((value) {
      EasyLoading.dismiss();

      BottombarController bottombarController = Get.find();
      print('1');
      bottombarController.onUpdated(0);
      print('2');

      EasyLoading.dismiss();
      print('3');

      // NotificationC
      try {
        print('4');

        Get.delete<PhotoshootController>();
        Get.delete<ChatControllerGetx>();
      } catch (e) {
        print(e);
      }
      PersistentNavBarNavigator.pushNewScreen(context,
          withNavBar: false, screen: const SplashScreen());
    });
  }
}
