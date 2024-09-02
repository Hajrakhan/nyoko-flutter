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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(
                          6,
                          (index) => Container(
                            width: 62,
                            height: 70,
                            child: TextField(
                              controller: controller.otpControllers[index],
                              keyboardType: TextInputType.number,
                              maxLength: 1,
                              cursorHeight: 30,

                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: ColorConsts.kHeadingsAndLogosColor,
                              ),

                              cursorColor: ColorConsts.kTextColor,
                              //do not allow user to enter characters
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              textAlign: TextAlign.center,

                              decoration: const InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 24, horizontal: 5),
                                counterText: '',
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    width: 2,
                                    color: ColorConsts.kCardsColor,
                                  ),
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(12),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    width: 2,
                                    color: ColorConsts.kCardsColor,
                                  ),
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(12),
                                  ),
                                ),
                                filled: true,
                              ),
                              onChanged: (value) {
                                print(value.length);
                                if (value.length == 1) {
                                  switch (index) {
                                    case 0:
                                      FocusScope.of(context).requestFocus(
                                          controller.focusNode2.value);
                                      break;
                                    case 1:
                                      FocusScope.of(context).requestFocus(
                                          controller.focusNode3.value);
                                      break;
                                    case 2:
                                      FocusScope.of(context).requestFocus(
                                          controller.focusNode4.value);
                                      break;
                                    case 3:
                                      FocusScope.of(context).requestFocus(
                                          controller.focusNode5.value);
                                      break;
                                    case 4:
                                      FocusScope.of(context).requestFocus(
                                          controller.focusNode6.value);
                                      break;
                                    case 5:
                                      break;
                                  }
                                } else {
                                  switch (index) {
                                    case 0:
                                      FocusScope.of(context).requestFocus(
                                          controller.focusNode1.value);
                                      break;
                                    case 1:
                                      FocusScope.of(context).requestFocus(
                                          controller.focusNode1.value);
                                      break;
                                    case 2:
                                      FocusScope.of(context).requestFocus(
                                          controller.focusNode2.value);
                                      break;
                                    case 3:
                                      FocusScope.of(context).requestFocus(
                                          controller.focusNode3.value);
                                      break;
                                    case 4:
                                      FocusScope.of(context).requestFocus(
                                          controller.focusNode4.value);
                                      break;
                                    case 5:
                                      FocusScope.of(context).requestFocus(
                                          controller.focusNode5.value);
                                      break;
                                    case 6:
                                      break;
                                  }
                                }
                              },
                              focusNode: controller.getFocusNode(index),
                            ),
                          ),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    6,
                    (index) => SizedBox(
                      width: 50,
                      height: 59,
                      child: TextField(
                        controller: controller.otpControllers[index],
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        cursorHeight: 30,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w600,
                          color: ColorConsts.kTextColor,
                        ),

                        cursorColor: ColorConsts.kTextColor,
                        //do not allow user to enter characters
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textAlign: TextAlign.center,

                        decoration: const InputDecoration(
                          contentPadding:
                              EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                          focusColor: ColorConsts.kCardsColor,
                          fillColor: ColorConsts.kCardsColor,
                          counterText: '',
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Colors.transparent,
                            ),
                            borderRadius: BorderRadius.all(
                              Radius.circular(12),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Colors.transparent,
                            ),
                            borderRadius: BorderRadius.all(
                              Radius.circular(12),
                            ),
                          ),
                          filled: true,
                        ),
                        onChanged: (value) {
                          if (value.length == 1) {
                            switch (index) {
                              case 0:
                                FocusScope.of(context)
                                    .requestFocus(controller.focusNode2.value);
                                break;
                              case 1:
                                FocusScope.of(context)
                                    .requestFocus(controller.focusNode3.value);
                                break;
                              case 2:
                                FocusScope.of(context)
                                    .requestFocus(controller.focusNode4.value);
                                break;
                              case 3:
                                FocusScope.of(context)
                                    .requestFocus(controller.focusNode5.value);
                                break;
                              case 4:
                                FocusScope.of(context)
                                    .requestFocus(controller.focusNode6.value);
                                break;
                              case 5:
                                controller.focusNode6.value.unfocus();
                                break;
                            }
                          }
                        },
                        focusNode: controller.getFocusNode(index),
                      ),
                    ),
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
      ),
    );
  }

  @override
  void dispose() {
    print('disponse');
    Get.delete<SignupInviteController>();
  }
}
