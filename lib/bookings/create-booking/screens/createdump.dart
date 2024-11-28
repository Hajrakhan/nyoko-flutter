import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/widgets/CreateReusedWidget.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/bookings/create-booking/widgets/select-location-screen.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';

class CreateBookingScreenDump extends StatelessWidget {
  CreateBookingScreenDump({
    super.key,
  });
  PhotoshootController photoshootController = Get.find();
  CreateBookingController createBookingController = Get.find();
  AccountController accountController = Get.put(AccountController());
  bool isWeb = true;

  @override
  Widget build(BuildContext context) {
    createBookingController.getCurrency();

    return Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(leading: backButton(context)),
        body: Padding(
            padding: const EdgeInsets.only(
                left: AlignmentConstants.horizontalPadding,
                right: AlignmentConstants.horizontalPadding),
            child: SingleChildScrollView(
              child: GestureDetector(
                  onTap: (() => FocusScope.of(context).unfocus()),
                  child: Form(
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        const SizedBox(height: 20),
                        Padding(
                          padding: kIsWeb
                              ? EdgeInsets.zero
                              : EdgeInsets.only(
                                  bottom:
                                      MediaQuery.of(context).viewInsets.bottom),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              WebReusedWidgets.headingWidget(
                                  AppString.changeEmailHeading),
                              inputField(
                                  context: context,
                                  isWeb: isWeb,
                                  title: TextFieldHint.repeatEmail,
                                  controller:
                                      accountController.repatEmailController,
                                  obscureText: false,
                                  inputType: TextInputType.emailAddress,
                                  validator: Validators.validateEmail),
                              const SizedBox(height: 30),
                              inputField(
                                  context: context,
                                  isWeb: isWeb,
                                  inputType: TextInputType.visiblePassword,
                                  title: TextFieldHint.currentPassword,
                                  controller:
                                      accountController.passwordController,
                                  obscureText:
                                      accountController.showPassword.value
                                          ? false
                                          : true,
                                  maxLines: 1,
                                  trailingIcon: GestureDetector(
                                    onTap: accountController.onIconClick,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                          right: 5, top: 5),
                                      child: Icon(
                                        accountController.showPassword.value
                                            ? Icons.visibility
                                            : Icons.visibility_off,
                                        color: Colors.grey,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                  // keyboardType: TextInputType.visiblePassword,
                                  validator: Validators.passwordValidation),
                              const SizedBox(height: 20),
                              inputField(
                                context: context,
                                isWeb: isWeb,
                                title: TextFieldHint.newEmail,
                                controller:
                                    accountController.newEmailController,
                                obscureText: false,
                                inputType: TextInputType.emailAddress,
                                validator: Validators.validateEmail,
                                maxLines: 1,
                              ),
                              const SizedBox(height: 20),
                              inputField(
                                  context: context,
                                  isWeb: isWeb,
                                  title: TextFieldHint.repeatEmail,
                                  controller:
                                      accountController.repatEmailController,
                                  obscureText: false,
                                  inputType: TextInputType.emailAddress,
                                  validator: Validators.validateEmail),
                              const SizedBox(height: 30),
                            ],
                          ),
                        ),
                      ]))),
            )));
  }
}

class CreateBookingScreenDump1 extends StatelessWidget {
  CreateBookingScreenDump1({
    super.key,
    required this.profile,
  });
  final PhotographerFullProfile profile;
  PhotoshootController photoshootController = Get.find();
  CreateBookingController createBookingController = Get.find();

  @override
  Widget build(BuildContext context) {
    createBookingController.getCurrency();

    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(),
        body: GestureDetector(
          onTap: (() => FocusScope.of(context).unfocus()),
          child: Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Column(
              children: [
                CreateReusedWidget.bookingDescriptionWidget(context),
                CreateReusedWidget.bookingDescriptionWidget(context),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
