import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/auth/message.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/backend/common.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/models/feedback.dart';
import 'package:nyoko/models/invite.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/screens/profile-screen.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';

class SettingController extends GetxController {
  RxInt selectedTab = 0.obs;

  AuthController authController = Get.find();
  RxInt isSelected = 0.obs;

  bool get isLogedIn => authController.isAuth;

  String termsAndConditionsUrl = 'https://nyoko.com/terms-and-conditions';
  String privacyPolicyUrl = 'https://nyoko.com/privacy-policy';
  ChatControllerGetx chatControllerGetx = Get.find();

  //contact us
  final TextEditingController emailController = TextEditingController();
  final TextEditingController questionController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();

  RxBool areYouPhotographer = false.obs;
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool isLoading = false;
  RxString error = "".obs;
  RxString isAbleToRequest = "".obs;
  RxBool isError = false.obs;

  clearFeilds() {
    emailController.text = "";
    questionController.text = "";
    detailsController.text = "";
    isError.value = false;
    error.value = "";
    areYouPhotographer = false.obs;
  }

  shareFeedback(context, String fullname, String email, isWeb) {
    if (questionController.text.isEmpty || detailsController.text.isEmpty) {
      isError.value = true;
      error.value = 'Please fill out all required fields';
    } else {
      if (formKey.currentState!.validate()) {
        EasyLoading.show(status: 'Submitting...');
        FeedbackModel feedbackModel = FeedbackModel(
          name: fullname,
          subject: questionController.text,
          message: detailsController.text,
          email: email,
        );
        ScreenArguments args;
        CommonFunctinalities.sendFeedback(feedbackModel).then((value) => {
              if (value == 201)
                {
                  EasyLoading.dismiss(),
                  args = ScreenArguments(
                      message2: null,
                      title: 'Thank you',
                      message:
                          'Your message has been sent successfully. Our team will review it and get back to you as soon as possible.',
                      button: 'Back',
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pop();
                      }),
                  if (isWeb)
                    {
                      args.onPressed = () {
                        Navigator.of(context).pop();
                        isSelected.value = 0;
                        clearFeilds();

                        if (AuthController().isVerifiedPhotographer) {
                          GoRouter.of(context)
                              .replace('/${AppRoutes.dashbaordScreen}');
                        } else {
                          GoRouter.of(context)
                              .replace('/${AppRoutes.homeScreen}');
                        }
                      },
                      args.button = "Go back to Homepage",
                      WebReusedWidgets().successMessageBox(context, args)
                    }
                  else
                    {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) =>
                              SuccessMessageScreen(args: args)))
                    }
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

  onCancel(context, isWeb) {
    clearFeilds();
    if (isWeb) {
      selectedTab.value = 0;
      if (AuthController().isVerifiedPhotographer) {
        GoRouter.of(context).go('/${AppRoutes.dashbaordScreen}');
      } else {
        GoRouter.of(context).go('/${AppRoutes.homeScreen}');
      }
    } else {
      GoRouter.of(context).pop();
    }
  }

  Future<String> isProfileSubmittedForApproval() async {
    isAbleToRequest.value = await Profile.profileSubmittedForApproval();
    if (isAbleToRequest.value == 'approved') {
      LocalStorage storage = LocalStorage('nyoko');
      storage.deleteItem('data_verified');
      storage.setItem('data_verified', true);
    }
    return isAbleToRequest.value;
  }

  inviteOther(context, isWeb) {
    if (emailController.text.isNotEmpty) {
      isError.value = false;
      error.value = '';
      if (formKey.currentState!.validate()) {
        EasyLoading.show(status: 'Inviting...');
        ScreenArguments args;
        CommonFunctinalities.sendInvite(
                InviteModel(email: emailController.text))
            .then((value) => {
                  if (value == 201)
                    {
                      EasyLoading.dismiss(),
                      args = ScreenArguments(
                          message2: null,
                          title: 'Invitation Sent',
                          message: 'Invitation sent successfully.',
                          button: 'Back',
                          onPressed: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).pop();
                          }),
                      if (isWeb)
                        {
                          args.onPressed = () {
                            Navigator.of(context).pop();
                            isSelected.value = 0;
                            if (AuthController().isVerifiedPhotographer) {
                              GoRouter.of(context)
                                  .replace('/${AppRoutes.dashbaordScreen}');
                            } else {
                              GoRouter.of(context)
                                  .replace('/${AppRoutes.homeScreen}');
                            }
                          },
                          args.button = "Go back to Homepage",
                          WebReusedWidgets().successMessageBox(context, args)
                        }
                      else
                        {
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (context) =>
                                  SuccessMessageScreen(args: args)))
                          // PersistentNavBarNavigator.pushNewScreen(context,
                          //     screen: SuccessMessageScreen(args: args))
                        }
                    }
                  else
                    {
                      EasyLoading.dismiss(),
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => SuccessMessageScreen(
                                args: ScreenArguments(
                                    message2: null,
                                    title: 'Invitation failed',
                                    message:
                                        'Invitation failed, please try again',
                                    button: 'Try again',
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                      Navigator.of(context).pop();
                                    }),
                              )))
                    }
                });
      }
    } else {
      isError.value = true;
      error.value = 'Please fill out all required fields';
    }
  }

  Future<void> switchToEditProfile(context, isWeb) async {
    EasyLoading.show(status: 'Switching');

    Profile.switchProfile().then((value) async {
      ProfileController profileController = Get.put(ProfileController());
      await profileController.getFullProfile();
      profileController.initializeController();
      Navigator.of(context).pop();
      EasyLoading.dismiss();
      chatControllerGetx.getUnreadMessagesCount();
      BottombarController bottombarController = Get.find();

      bottombarController.onUpdated(4);

      if (!isWeb) {
        GoRouter.of(context)
            .go('/${AppRoutes.settinScreen}/${AppRoutes.profileScreen}');
      } else {
        GoRouter.of(context).go('/${AppRoutes.profileScreen}');
      }
    });
  }

  Future<void> switchProfile(context, isWeb) async {
    EasyLoading.show(status: 'Switching');
    Profile.switchProfile().then((value) {
      EasyLoading.dismiss();
      isSelected.value = 0;
      BottombarController bottombarController = Get.find();
      chatControllerGetx.getUnreadMessagesCount();

      bottombarController.onUpdated(0);
      if (isWeb) {
        if (value == "user") {
          GoRouter.of(context).replace('/${AppRoutes.homeScreen}');
        } else {
          GoRouter.of(context).replace('/${AppRoutes.dashbaordScreen}');
        }
      } else {
        if (value == "user") {
          GoRouter.of(context).go('/${AppRoutes.homeScreen}');
        } else {
          GoRouter.of(context).go('/${AppRoutes.dashbaordScreen}');
        }
      }
    });
  }
}
