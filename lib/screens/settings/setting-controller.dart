import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:localstorage/localstorage.dart';
import 'package:qap/Utils/consts/routes.dart';
import 'package:qap/Utils/functions/encryption.dart';
import 'package:qap/Utils/text_consts/errors/validation_errors.dart';
import 'package:qap/auth/message.dart';
import 'package:qap/auth/widgets/web-resued-widget.dart';
import 'package:qap/backend/common.dart';
import 'package:qap/backend/profile.dart';
import 'package:qap/models/feedback.dart';
import 'package:qap/models/invite.dart';
import 'package:qap/screens/notifications/controller/chat_controller.dart';
import 'package:qap/backend/analytics.dart';
import 'package:qap/screens/settings/profile/controller/profile-controller.dart';
import 'package:qap/splash/auth_controller.dart';
import 'package:qap/Utils/navigation/bottombarnew.dart';

class SettingController extends GetxController {
  RxInt selectedTab = 0.obs;

  AuthController authController = Get.find();
  RxInt isSelected = 0.obs;

  bool get isLogedIn => authController.isAuth;

  String termsAndConditionsUrl = 'https://qap.qa/terms-and-conditions';
  String privacyPolicyUrl = 'https://qap.qa/privacy-policy';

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

  shareFeedback(context, String fullname, String email, isWeb) async {
    if (questionController.text.trim().isEmpty ||
        detailsController.text.trim().isEmpty) {
      isError.value = true;
      error.value = ValidationErrors.pleaseFillAllFields;
    } else {
      if (formKey.currentState!.validate()) {
        EasyLoading.show(status: 'Submitting...');
        ScreenArguments args;
        int value = await CommonFunctinalities.sendFeedback(FeedbackModel(
          name: fullname,
          subject: questionController.text,
          message: detailsController.text,
          email: email,
        ));
        EasyLoading.dismiss();

        if (value == 201) {
          Analytics.trackCustomEvent('feedback_submit_success', 'profile',
              metadata: {
                'source': isWeb ? 'web' : 'app',
              });
          args = ScreenArguments(
              message2: null,
              title: 'Thank you',
              message:
                  'Your message has been sent successfully. Our team will review it and get back to you as soon as possible.',
              button: 'Back',
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              });
          if (isWeb) {
            args.onPressed = () {
              Navigator.of(
                context,
              ).pop(); // This targets the root Navigator.

              isSelected.value = 0;
              clearFeilds();

              if (AuthController().isVerifiedPhotographer) {
                GoRouter.of(context).replace('/${AppRoutes.dashbaordScreen}');
              } else {
                GoRouter.of(context).replace('/${AppRoutes.homeScreen}');
              }
            };
            args.button = "Go Back to Homepage";
            WebReusedWidgets().successMessageBox(context, args);
          } else {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => SuccessMessageScreen(args: args)));
          }
        } else {
          Analytics.trackCustomEvent('feedback_submit_failure', 'profile',
              metadata: {
                'source': isWeb ? 'web' : 'app',
                'status_code': value,
              });
          EasyLoading.dismiss();
          isError.value = true;
          error.value = SystemErrorMessages.failedToAddFeedback;
        }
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
                      Analytics.trackCustomEvent(
                          'invite_submit_success', 'profile',
                          metadata: {
                            'source': isWeb ? 'web' : 'app',
                          }),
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
                            Navigator.of(
                              context,
                            ).pop(); // This targets the root Navigator.

                            isSelected.value = 0;
                            if (AuthController().isVerifiedPhotographer) {
                              GoRouter.of(context)
                                  .replace('/${AppRoutes.dashbaordScreen}');
                            } else {
                              GoRouter.of(context)
                                  .replace('/${AppRoutes.homeScreen}');
                            }
                          },
                          args.button = "Go Back to Homepage",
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
                      Analytics.trackCustomEvent(
                          'invite_submit_failure', 'profile',
                          metadata: {
                            'source': isWeb ? 'web' : 'app',
                            'status_code': value,
                          }),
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
      error.value = ValidationErrors.pleaseFillAllFields;
    }
  }

  Future<void> switchToEditProfile(context, isWeb) async {
    if (!AuthController().isVerifiedPhotographer) {
      EasyLoading.show(status: 'Switching');

      String value = await Profile.switchProfile();
    }
    ProfileController profileController = Get.put(ProfileController());
    await profileController.getFullProfile();
    profileController.initializeController();
    Navigator.of(context).pop();
    EasyLoading.dismiss();
    ChatControllerGetx chatControllerGetx = Get.find();

    chatControllerGetx.getUnreadMessagesCount();
    BottombarController bottombarController = Get.find();
    bottombarController.onUpdated(4);

    if (!isWeb) {
      GoRouter.of(context).go(
          '/${AppRoutes.settinScreen}/${AppRoutes.profileScreen}/${encodeBookingId(0.toString())}');
    } else {
      GoRouter.of(context).go(
          '/${AppRoutes.settinScreen}/${AppRoutes.profileScreen}/${encodeBookingId(0.toString())}');
    }
  }

  Future<void> switchProfile(context, isWeb) async {
    EasyLoading.show(status: 'Switching');
    Profile.switchProfile().then((value) {
      EasyLoading.dismiss();
      isSelected.value = 0;
      BottombarController bottombarController = Get.find();
      ChatControllerGetx chatControllerGetx = Get.find();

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
