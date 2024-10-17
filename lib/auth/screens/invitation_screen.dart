import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/auth/controller/invite_controller.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';

class SignupInvitationScreen extends GetView<SignupInviteController> {
  SignupInvitationScreen({super.key});
  @override
  SignupInviteController controller = Get.put(SignupInviteController());

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return web(context);
      } else {
        return app(context);
      }
    });
  }

  Widget web(context) {
    return Scaffold(
      body: Center(
        child: Container(
            width: AlignmentConstants.formWidth,
            child: SingleChildScrollView(
              child: Obx(() => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      WebReusedWidgets.headingWidget(
                        AppString.addInviteCode,
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      controller.error.value != ""
                          ? Container(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InfoWidget(
                                content: controller.error.value,
                                type: controller.isError.value == true
                                    ? AppString.error
                                    : AppString.success,
                              ),
                            )
                          : const SizedBox.shrink(),
                      WebReusedWidgets.bodyWidget(
                          title: AppString.addInivteCodebody,
                          maxLines: 2,
                          color: ColorConsts.kBodyTextColor),
                      const SizedBox(
                        height: 40,
                      ),
                      // otp inputs
                      Form(
                        key: controller.formKey2,
                        child: Column(
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              child: TextFormField(
                                controller: controller.otpController,
                                cursorColor: ColorConsts.kTextColor,
                                decoration: InputDecoration(
                                  focusColor: ColorConsts.kCardsColor,
                                  fillColor: ColorConsts.kCardsColor,
                                  filled: true,
                                  hintText: '000000',
                                  hintStyle:
                                      const TextStyle(color: Colors.grey),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                      color: Colors.transparent,
                                      width: 0,
                                    ),
                                    gapPadding: 4,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                      color: Colors.transparent,
                                      width: 0,
                                    ),
                                    gapPadding: 0,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                      color: Colors.transparent,
                                      width: 0,
                                    ),
                                    gapPadding: 0,
                                  ),
                                ),
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                onTapOutside: (event) =>
                                    FocusScope.of(context).unfocus(),
                                onEditingComplete: () =>
                                    FocusScope.of(context).unfocus(),
                                maxLength: 6,
                                style: const TextStyle(
                                    fontSize: 24, letterSpacing: 10),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter OTP';
                                  }
                                  if (value.length != 6) {
                                    return 'OTP must be 6 digits';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 40,
                      ),
                      // verify button
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.9,
                        child: WebbuttonCustom(
                          title: 'Next',
                          context: context,
                          onPressed: () => controller.verifyInvite(context),
                        ),
                      ),
                    ],
                  )),
            )),
      ),
    );
  }

  Widget app(context) {
    return Scaffold(
        appBar: AppBar(),
        body: GestureDetector(
          onTap: (() => FocusScope.of(context).unfocus()),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 10,
                  ),
                  ReusedWidgets.headingWidget(
                    AppString.addInviteCode,
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  controller.error.value != ""
                      ? Container(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InfoWidget(
                            content: controller.error.value,
                            type: controller.isError.value == true
                                ? AppString.error
                                : AppString.success,
                          ),
                        )
                      : const SizedBox.shrink(),
                  ReusedWidgets.bodyWidget(
                      title: AppString.addInivteCodebody,
                      maxLines: 2,
                      color: ColorConsts.kBodyTextColor),
                  const SizedBox(
                    height: 40,
                  ),
                  // otp inputs
                  Form(
                    key: controller.formKey2,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: TextFormField(
                            controller: controller.otpController,
                            cursorColor: ColorConsts.kTextColor,
                            decoration: InputDecoration(
                              focusColor: ColorConsts.kCardsColor,
                              fillColor: ColorConsts.kCardsColor,
                              filled: true,
                              hintText: '000000',
                              hintStyle: const TextStyle(color: Colors.grey),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Colors.transparent,
                                  width: 0,
                                ),
                                gapPadding: 4,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Colors.transparent,
                                  width: 0,
                                ),
                                gapPadding: 0,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Colors.transparent,
                                  width: 0,
                                ),
                                gapPadding: 0,
                              ),
                            ),
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onTapOutside: (event) =>
                                FocusScope.of(context).unfocus(),
                            onEditingComplete: () =>
                                FocusScope.of(context).unfocus(),
                            maxLength: 6,
                            style: const TextStyle(
                                fontSize: 24, letterSpacing: 10),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter OTP';
                              }
                              if (value.length != 6) {
                                return 'OTP must be 6 digits';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 40,
                  ),
                  // verify button
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.9,
                    child: buttonCustom(
                      title: 'Next',
                      context: context,
                      onPressed: () => controller.verifyInvite(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ));
  }

  @override
  void dispose() {
    print('disponse');
    Get.delete<SignupInviteController>();
  }
}
