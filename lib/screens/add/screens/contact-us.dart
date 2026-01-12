import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:qap/Utils/reused-widgets/backbutton_icon.dart';

import 'package:flutter/gestures.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qap/Utils/consts/alignment_consts.dart';
import 'package:qap/Utils/consts/web-styles.dart';
import 'package:qap/Utils/functions/validators.dart';
import 'package:qap/Utils/text_consts/app_strings.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/routes.dart';
import 'package:qap/Utils/text_consts/errors/validation_errors.dart';
import 'package:qap/Utils/text_consts/text_field_hints.dart';
import 'package:qap/auth/controller/login_controller.dart';
import 'package:qap/auth/controller/signup_controller.dart';
import 'package:qap/auth/widgets/reused_widgets.dart';
import 'package:qap/Utils/reused-widgets/button.dart';
import 'package:qap/Utils/reused-widgets/infowidget.dart';
import 'package:qap/auth/widgets/web-resued-widget.dart';
import 'package:qap/backend/analytics.dart';
import 'package:qap/screens/add/add-controller.dart';
import 'package:qap/screens/settings/profile/widgets/inpurfeild.dart';

class GetInTouchScreen extends StatefulWidget {
  const GetInTouchScreen({super.key});

  @override
  State<GetInTouchScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<GetInTouchScreen> {
  AddController controller = Get.put(AddController());
  final yourScrollController = ScrollController();
  final formKey1 = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    controller.clearController();
    Analytics.trackPageView('/get-in-touch', 'Get in Touch');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          leading: backButton((context)),
        ),
        resizeToAvoidBottomInset: true,
        extendBodyBehindAppBar: true,
        extendBody: true,
        // resizeToAvoidBottomInset: true,
        body: Obx(() => controller.showSuccess.value == true
            ? _buildSuccessScreen(context)
            : Container(
                // height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width,
                padding: const EdgeInsets.only(
                  top: 30,
                  left: 20,
                  right: 20,
                ),
                child: SingleChildScrollView(
                  controller: controller.yourScrollController,
                  child: Obx(() => Form(
                        key: formKey1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const SizedBox(
                              height: kIsWeb ? 40 : 100,
                            ),
                            ReusedWidgets.headingWidget(
                              "Business? Get in touch",
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            ReusedWidgets.bodyWidget(
                                title: "Provide your details"),
                            controller.error.value != ""
                                ? Container(
                                    padding: const EdgeInsets.only(
                                        bottom: 10, top: 20),
                                    child: InfoWidget(
                                      content: controller.error.value,
                                      type: controller.isError.value == true
                                          ? AppString.error
                                          : AppString.success,
                                    ),
                                  )
                                : const SizedBox.shrink(),
                            const SizedBox(
                              height: 15,
                            ),
                            inputField(
                                context: context,
                                title: "Business Name",
                                controller:
                                    controller.businessNameController.value,
                                obscureText: false,
                                inputType: TextInputType.name,
                                validator: Validators.fullNameValidation),
                            const SizedBox(
                              height: 15,
                            ),
                            inputField(
                                context: context,
                                title: TextFieldHint.emailFeildHint,
                                controller: controller.emailController.value,
                                obscureText: false,
                                inputType: TextInputType.emailAddress,
                                validator: Validators.validateEmail),
                            const SizedBox(
                              height: 15,
                            ),
                            inputField(
                                context: context,
                                prefixText: true,
                                title: TextFieldHint.phonenumberHint,
                                controller:
                                    controller.phoneNumberController.value,
                                obscureText: false,
                                inputType: TextInputType.number,
                                validator: Validators.phoneValidation),
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 4.0, left: 4.0),
                              child: Text(
                                'Enter your 8-digit phone number (e.g., 50123521).',
                                style: AppStyles.h10(),
                              ),
                            ),
                            const SizedBox(
                              height: 15,
                            ),
                            inputField(
                                context: context,
                                isWeb: false,
                                title: TextFieldHint.aditionalinformation,
                                maxLines: 5,
                                showCounter: true,
                                minLines: 5,
                                maxLength: 1500,
                                controller: controller.detailsControler.value,
                                obscureText: false,
                                trailingIcon: null,
                                inputType: TextInputType.text,
                                validator: (value) {
                                  if (value.isEmpty) {
                                    return ValidationErrors.emptyDetails;
                                  } else if (value.length < 10) {
                                    return "Description must be at least 10 characters long";
                                  }
                                  return null;
                                }),
                            const SizedBox(
                              height: 20,
                            ),
                            buttonCustom(
                                context: context,
                                title: "Submit",
                                onPressed: () {
                                  if (!formKey1.currentState!.validate()) {
                                    return;
                                  } else {
                                    controller.getInTouch(context);
                                  }
                                }),
                            const SizedBox(height: 20),
                            AlignmentConstants().bottomPaddingConst(context)
                          ],
                        ),
                      )),
                ),
              )));
  }

  Widget _buildSuccessScreen(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(2), // border thickness

              child: CircleAvatar(
                backgroundColor:
                    ColorConsts.kAcceptButtonColor.withOpacity(0.5),
                radius: 20,
                child: const Icon(Icons.check,
                    color: ColorConsts.kAcceptButtonColor),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Quote Submitted",
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            const SizedBox(height: 10),
            const Text(
              "Your quote was submitted successfully.\nWe'll get back to you as soon as possible.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => GoRouter.of(context).go('/home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text("Done",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
