import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/auth/controller/signup_controller.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';

class OtpVerificationScreen extends StatelessWidget {
  OtpVerificationScreen({super.key});
  SignupController controller = Get.put(SignupController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ReusedWidgets.headingWidget(
          AppString.oTPVerificationHeading,
        ),
      ),
      body: GestureDetector(
        onTap: (() => FocusScope.of(context).unfocus()),
        onHorizontalDragDown: (o) => FocusScope.of(context).unfocus(),
        child: Obx(() => Column(
              children: [
                const SizedBox(
                  height: 60,
                ),

                controller.error.value != ""
                    ? Container(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InfoWidget(
                          content: controller.error!.value,
                          type: controller.isError.value == true
                              ? AppString.error
                              : AppString.success,
                        ),
                      )
                    : const SizedBox.shrink(),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style:
                        AppStyles.smallBodySemiBold(ColorConsts.kBodyTextColor),
                    children: [
                      TextSpan(
                        text: AppString.otpVerificationBody,
                      ),
                      TextSpan(
                        text: controller.emailController.value.text,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  height: 30,
                ),
                // otp inputs
                Form(
                  key: controller.formKey2,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      6,
                      (index) => SizedBox(
                        width: 50,
                        child: TextField(
                          controller: controller.otpControllers[index],
                          keyboardType: TextInputType.number,
                          maxLength: 1,
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            focusColor: ColorConsts.kHeadingsAndLogosColor,
                            fillColor: ColorConsts.kHeadingsAndLogosColor,
                            counterText: '',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color:
                                    Colors.white, // Change the color to white
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color:
                                    Colors.white, // Change the color to white
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: ColorConsts.kHeadingsAndLogosColor,
                              ),
                            ),
                          ),
                          onChanged: (value) {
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
                ),
                const SizedBox(
                  height: 20,
                ),
                // resend otp button
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppString.otpNotRecieved,
                      style: AppStyles.captionSemiBold(),
                    ),
                    TextButton(
                      onPressed: controller.resendOTP,
                      child: Text(AppString.resenedOtp),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 20,
                ),
                // verify button
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: buttonCustom(
                      context: context,
                      title: AppString.otpVerificationButton,
                      onPressed: () => controller.verifyOtp(context)),
                ),
              ],
            )),
      ),
    );
  }
}
