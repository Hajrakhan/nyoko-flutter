import 'dart:convert';

import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart'
    show TextFieldHint;
import 'package:nyoko/auth/controller/signup_controller.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/not-used-screen/homescreen/models/map-location-category.dart';
import 'package:nyoko/screens/map-screens/controller/map_controller.dart';
import 'package:nyoko/screens/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/splash/auth_controller.dart';

class RecomedationScreenLoggedOut extends StatefulWidget {
  bool isWeb;
  RecomedationScreenLoggedOut({super.key, this.isWeb = false});

  @override
  State<RecomedationScreenLoggedOut> createState() =>
      _RecomedationScreenState();
}

class _RecomedationScreenState extends State<RecomedationScreenLoggedOut> {
  int currentStep = 1;
  final formKey1 = GlobalKey<FormState>();
  SignupController controller = Get.put(SignupController());
  MapController homeController = Get.find();
  AuthController authController = Get.find<AuthController>();
  RxList<MapLocationCategory?> selectedCategory =
      RxList<MapLocationCategory?>([]);
  int maxAllowedCategories = 3;
  @override
  void initState() {
    controller.emailController.value.text = "";
    controller.nameController.value.text = "";
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.isWeb ? MyAppBar() : null,
      backgroundColor: ColorConsts.kBackgroundColor,
      body: Container(
          padding: widget.isWeb
              ? EdgeInsets.symmetric(
                  horizontal: MediaQuery.of(context).size.width * 0.2,
                  vertical: 50)
              : const EdgeInsets.only(
                  right: AlignmentConstants.horizontalPadding,
                  top: 30,
                  left: AlignmentConstants.horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step Indicator Header
              if (currentStep <= 2) _buildStepIndicator(),
              const SizedBox(height: 30),
              // Header
              _buildHeader(),
              const SizedBox(
                height: 20,
              ),
              Expanded(
                child: _buildStepContent(),
              ),
            ],
          )),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          // Progress indicators
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 32,
                  height: 8,
                  decoration: BoxDecoration(
                    color: currentStep >= 1
                        ? ColorConsts.blueColor
                        : Colors.grey[600],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 32,
                  height: 8,
                  decoration: BoxDecoration(
                    color: currentStep >= 2
                        ? ColorConsts.blueColor
                        : Colors.grey[600],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),

          // Spacer
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (currentStep < 3)
          Text(
            _getStepTitle(),
            style: AppStyles.h20Bold(color: ColorConsts.kHeadingsAndLogosColor),
          ),
        if (currentStep < 3)
          Text(
            _getStepBody(),
            style: AppStyles.body(color: ColorConsts.kBodyTextColor),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildStepContent() {
    switch (currentStep) {
      case 1:
        return _buildCategoryStep();
      case 2:
        return _buildImageUploadStep();
      case 3:
        return _buildSuccessStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildCategoryStep() {
    print(selectedCategory.length);
    print(selectedCategory);

    return Obx(
      () => Container(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12, // horizontal gap
            runSpacing: 12, // vertical gap
            children: List.generate(homeController.mapLocationCategories.length,
                (index) {
              final cat = homeController.mapLocationCategories[index];
              final isSelected = selectedCategory.contains(cat);
              return GestureDetector(
                onTap: () {
                  print(selectedCategory.length);
                  setState(() {
                    if (isSelected) {
                      selectedCategory.remove(cat);
                    } else {
                      if (selectedCategory.length >= maxAllowedCategories) {
                        showSnackBar(
                            "You can select up to $maxAllowedCategories categories",
                            false,
                            context);
                        return;
                      } else {
                        selectedCategory.add(cat);
                      }
                    }
                  });
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? ColorConsts.kBodyTextColor
                        : Colors.transparent,
                    border: Border.all(color: Colors.grey.shade500),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Image.asset(
                      'assets/category-icons/${cat.icon}',
                      width: 14,
                      color: isSelected
                          ? Colors.black
                          : Colors
                              .white, // 👈 works only if the PNG is single-color (acts like a tint)
                    ),
                    SizedBox(width: 4),
                    Text(
                      cat.name!,
                      style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.black : Colors.white),
                    )
                  ]),
                ),
              );
            }),
          ),
          if (selectedCategory.length > maxAllowedCategories)
            Text(
              "You can select up to $maxAllowedCategories categories",
              style: AppStyles.body(color: Colors.red),
            ),
          const SizedBox(height: 40),
          Container(
            width: double.infinity,
            // constraints: const BoxConstraints(maxWidth: 400),
            child: ElevatedButton(
              onPressed: _handleNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[300],
                foregroundColor: Colors.black,
                padding: widget.isWeb
                    ? const EdgeInsets.symmetric(vertical: 15)
                    : const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Text(
                "Next",
                style: AppStyles.bodyBold(color: Colors.black),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      )),
    );
  }

  Widget _buildImageUploadStep() {
    return Container(
        child: Form(
      key: formKey1,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          inputField(
              context: context,
              title: TextFieldHint.fullnameFieldHint,
              controller: controller.nameController.value,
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

          SizedBox(
            height: 30,
          ),

          // Navigation Buttons
          Container(
            width: double.infinity,
            // constraints: const BoxConstraints(maxWidth: 400),

            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _handlePrevious,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: ColorConsts.kHeadingsAndLogosColor,
                      padding: widget.isWeb
                          ? const EdgeInsets.symmetric(vertical: 15)
                          : const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                        side:
                            const BorderSide(color: ColorConsts.kBodyTextColor),
                      ),
                    ),
                    child: Text(
                      "Previous",
                      style: AppStyles.bodyBold(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _handleSubmit(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      foregroundColor: Colors.black,
                      padding: widget.isWeb
                          ? const EdgeInsets.symmetric(vertical: 15)
                          : const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(
                      "Sign up",
                      style: AppStyles.bodyBold(color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    ));
  }

  Widget _buildSuccessStep() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle,
            color: ColorConsts.kAcceptButtonColor,
            size: 64,
          ),
          const SizedBox(height: 24),
          Text(
            "Interests Saved Successfully",
            style: AppStyles.h20Bold(),
          ),
          const SizedBox(height: 8),
          Text(
            "Your interests have been saved successfully. You'll now receive personalized recommendations based on your preferences.",
            style: AppStyles.body(color: ColorConsts.kBodyTextColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 400),
            child: ElevatedButton(
              onPressed: () => GoRouter.of(context).go('/home'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[300],
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                "Done",
                style: AppStyles.bodyBold(color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStepTitle() {
    switch (currentStep) {
      case 1:
        return "Discover Things To Do";
      case 2:
        return "Stay Updated";
      default:
        return "";
    }
  }

  String _getStepBody() {
    switch (currentStep) {
      case 1:
        return "Select what excites you";
      case 2:
        return "Enter your Details";

      default:
        return "";
    }
  }

  void _handleNext() {
    // Validate location on step 1
    // if (currentStep == 1) {
    //   if (createBookingController.location.value.isEmpty) {
    //     setState(() {
    //       locationError = "Please select a location on the map";
    //     });
    //     return;
    //   } else {
    //     setState(() {
    //       locationError = "";
    //     });
    //   }
    // }

    // // Determine max steps based on authentication
    // int maxSteps = isAuthenticated ? 3 : 4;

    // if (currentStep < maxSteps) {
    setState(() {
      currentStep++;
    });
    // }
  }

  void _handlePrevious() {
    if (currentStep > 1) {
      setState(() {
        currentStep--;
      });
    }
  }

  void _handleSubmit(context) async {
    // Validate form
    if (!formKey1.currentState!.validate()) {
      return;
    }

    // Validate categories are selected
    if (selectedCategory.isEmpty) {
      showSnackBar("Please select at least one category", false, context);
      return;
    }

    try {
      // Prepare category IDs as integers
      List<int> categoryIds = selectedCategory
          .map((cat) => int.tryParse(cat?.id ?? '0') ?? 0)
          .where((id) => id > 0)
          .toList();

      if (categoryIds.isEmpty) {
        showSnackBar("Invalid categories selected", false, context);
        return;
      }

      // Call the API
      final response = await ApiWrapper.setUserInterests(
        customerEmail: controller.emailController.value.text.trim(),
        name: controller.nameController.value.text.trim().isNotEmpty
            ? controller.nameController.value.text.trim()
            : null,
        categoryIds: categoryIds,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Map<String, dynamic> data = json.decode(response.body);

        await Auth.autoLogin(
            data['tokens']['access'], data['tokens']['refresh'], context);
        // Success - move to success step
        // setState(() {
        //   currentStep = 3;
        // });

        // Show success message
        showSnackBar("Interests saved successfully!", true, context);
        GoRouter.of(context)
            .replace('/recomended?${DateTime.now().millisecondsSinceEpoch}');
      } else {
        // Handle API error
        showSnackBar(
            "Failed to save interests. Please try again.", false, context);
      }
    } catch (e) {
      // Handle network or other errors
      showSnackBar(
          "An error occurred. Please check your connection and try again.",
          false,
          context);
      print("Error in _handleSubmit: $e");
    }
  }
}
