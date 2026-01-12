import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qap/Utils/consts/alignment_consts.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/app_styles.dart';
import 'package:qap/Utils/consts/routes.dart';
import 'package:qap/Utils/functions/validators.dart';
import 'package:qap/Utils/text_consts/loading_message.dart';
import 'package:qap/Utils/text_consts/text_field_hints.dart' show TextFieldHint;
import 'package:qap/auth/controller/signup_controller.dart';
import 'package:qap/backend/auth.dart';
import 'package:qap/backend/itinerary-services.dart';
import 'package:qap/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:qap/not-used-screen/homescreen/models/map-location-category.dart';
import 'package:qap/screens/itinaries/controller/itinerary-controller.dart';
import 'package:qap/screens/map-screens/controller/map_controller.dart';
import 'package:qap/screens/settings/profile/widgets/inpurfeild.dart';
import 'package:qap/splash/auth_controller.dart';
import 'package:qap/backend/analytics.dart';

class CreateItineraryScreen extends StatefulWidget {
  const CreateItineraryScreen({
    super.key,
  });

  @override
  State<CreateItineraryScreen> createState() => _RecomedationScreenState();
}

class _RecomedationScreenState extends State<CreateItineraryScreen> {
  int currentStep = 1;
  final formKey1 = GlobalKey<FormState>();
  SignupController controller = Get.put(SignupController());
  MapController homeController = Get.find();
  AuthController authController = Get.find<AuthController>();
  Rx<MapLocationCategory?> selectedCategory = Rx<MapLocationCategory?>(null);
  int maxAllowedCategories = 3;

  // New step data
  String? selectedMood;
  String? selectedBudget;
  String? selectedCompanion;
  int? selectedHours;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  String specificRequests = '';
  String avoidRequests = '';

  // OTP verification data
  bool isOtpSent = false;
  bool isVerifyingOtp = false;

  final List<String> moods = [
    'Relaxation',
    'Adventure',
    'Sightseeing',
    'Exploring',
    'Date',
    'Sports',
    'Food',
    'Shopping'
  ];

  final List<Map<String, String>> budgets = [
    {"icon": "\$", "text": "Low"},
    {"icon": "\$\$", "text": "Medium"},
    {"icon": "\$\$\$", "text": "High"},
  ];

  final List<String> companions = [
    'Alone',
    'Couple',
    'Family',
    'Friends',
  ];

  final List<int> hourOptions = [1, 2, 3, 4, 5, 6, 7, 8];
  @override
  void initState() {
    controller.emailController.value.text = "";
    controller.nameController.value.text = "";

    // Track onboarding start
    try {
      Analytics.trackCustomEvent('onboarding_started', 'other', metadata: {
        'platform': kIsWeb ? 'web' : 'mobile',
        'action': 'onboarding_started',
      });
    } catch (e) {
      print('Error tracking onboarding start: $e');
    }

    homeController.getFilteredCatagories();
    Analytics.trackPageView('/create-itinerary', 'Create Itinerary');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // If user is on OTP verification step (step 7), restart from step 1
        if (currentStep == 7) {
          _restartFromStepOne();
          return false; // Prevent default back navigation
        }
        // For other steps, allow normal back navigation
        if (currentStep > 1) {
          _handlePrevious();
          return false; // Prevent default back navigation, use our custom logic
        }
        return true; // Allow exit if on step 1
      },
      child: GestureDetector(
        onTap: () {
          // Close keyboard when tapping anywhere on the screen
          FocusScope.of(context).unfocus();
        },
        child: Scaffold(
          backgroundColor: ColorConsts.kBackgroundColor,
          body: Container(
              padding: EdgeInsets.only(
                  right: AlignmentConstants.horizontalPadding,
                  top: MediaQuery.of(context).padding.top,
                  left: AlignmentConstants.horizontalPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Step Indicator Header
                  if (currentStep <= 6) _buildStepIndicator(),
                  const SizedBox(height: 30),
                  // Header
                  _buildHeader(),
                  const SizedBox(
                    height: 20,
                  ),
                  Expanded(
                    child: _buildStepContent(context),
                  ),
                ],
              )),
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          // Back button
          if (currentStep > 1)
            GestureDetector(
              onTap: _handlePrevious,
              child: Icon(
                Icons.arrow_back,
                color: ColorConsts.kHeadingsAndLogosColor,
                size: 24,
              ),
            ),

          // Progress indicators
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(authController.isLoggedIn.value ? 5 : 6,
                  (index) {
                return Container(
                  margin: EdgeInsets.only(
                      right: index < (authController.isLoggedIn.value ? 4 : 5)
                          ? 4
                          : 0),
                  width: 24,
                  height: 6,
                  decoration: BoxDecoration(
                    color: currentStep > index
                        ? ColorConsts.blueColor
                        : Colors.grey[600],
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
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
        if (currentStep < 8)
          Text(
            _getStepTitle(),
            style: AppStyles.h20Bold(color: ColorConsts.kHeadingsAndLogosColor),
          ),
        if (currentStep < 8)
          Text(
            _getStepBody(),
            style: AppStyles.body(color: ColorConsts.kBodyTextColor),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildStepContent(context) {
    switch (currentStep) {
      case 1:
        return _buildMoodStep();
      case 2:
        return _buildBudgetStep();
      case 3:
        return _buildCompanionStep();
      case 4:
        return _buildDurationStep();
      case 5:
        return _buildSpecificsStep();
      case 6:
        // Only show signup step for non-logged-in users
        return authController.isLoggedIn.value
            ? _buildSuccessStep()
            : _buildSignUpStep();
      case 7:
        return _buildOtpVerificationStep(context);
      case 8:
        return _buildSuccessStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildMoodStep() {
    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.5,
          ),
          itemCount: moods.length,
          itemBuilder: (context, index) {
            final mood = moods[index];
            final isSelected = selectedMood == mood;
            return GestureDetector(
              onTap: () {
                Analytics.trackCustomEvent('onboarding_mood_select', 'other',
                    metadata: {
                      'mood': mood,
                      'step': 1,
                    });
                setState(() => selectedMood = mood);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.grey[900],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? Colors.white : Colors.grey[700]!,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      getMoodIcon(mood),
                      color: isSelected ? Colors.black : Colors.grey[400],
                      size: 24,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      mood,
                      style: AppStyles.body(
                        color: isSelected ? Colors.black : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const Spacer(),
        _buildNavigationButtons(),
      ],
    );
  }

  Widget _buildBudgetStep() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: budgets.map((budget) {
            final isSelected = selectedBudget == budget["text"];
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  Analytics.trackCustomEvent(
                      'onboarding_budget_select', 'other',
                      metadata: {
                        'budget': budget["text"],
                        'step': 2,
                      });
                  setState(() => selectedBudget = budget["text"]);
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : ColorConsts.kCardsColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? Colors.white : Colors.grey[700]!,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        budget["icon"]!,
                        style: TextStyle(
                          fontSize: 25,
                          color: isSelected ? Colors.black : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        budget["text"]!,
                        style: AppStyles.bodySemiBold(
                          color: isSelected ? Colors.black : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const Spacer(),
        _buildNavigationButtons(),
      ],
    );
  }

  Widget _buildCompanionStep() {
    return Column(
      children: [
        ...companions.map((companion) {
          final isSelected = selectedCompanion == companion;
          return GestureDetector(
            onTap: () {
              Analytics.trackCustomEvent('onboarding_companion_select', 'other',
                  metadata: {
                    'companion': companion,
                    'step': 3,
                  });
              setState(() => selectedCompanion = companion);
            },
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.grey[900],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.grey[700]!,
                ),
              ),
              child: Text(
                companion,
                style: AppStyles.bodyBold(
                  color: isSelected ? Colors.black : Colors.white,
                ),
              ),
            ),
          );
        }).toList(),
        const Spacer(),
        _buildNavigationButtons(),
      ],
    );
  }

  Widget _buildDurationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hours Selection
        Text(
          "How many hours do you have?",
          style: AppStyles.bodyBold(color: Colors.white),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[700]!),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: selectedHours,
              hint: Text(
                "Select hours",
                style: AppStyles.body(color: Colors.grey[400]!),
              ),
              dropdownColor: Colors.grey[900],
              style: AppStyles.body(color: Colors.white),
              icon: Icon(Icons.arrow_drop_down, color: Colors.grey[400]),
              items: hourOptions.map((hours) {
                return DropdownMenuItem<int>(
                  value: hours,
                  child: Text(
                    "$hours ${hours == 1 ? 'hour' : 'hours'}",
                    style: AppStyles.body(color: Colors.white),
                  ),
                );
              }).toList(),
              onChanged: (int? newValue) {
                Analytics.trackCustomEvent('onboarding_hours_select', 'other',
                    metadata: {
                      'hours': newValue,
                      'step': 4,
                    });
                setState(() {
                  selectedHours = newValue;
                  // Recalculate end time if start time is already selected
                  if (startTime != null && selectedHours != null) {
                    final startMinutes =
                        startTime!.hour * 60 + startTime!.minute;
                    final endMinutes = startMinutes + (selectedHours! * 60);
                    endTime = TimeOfDay(
                      hour: (endMinutes ~/ 60) % 24,
                      minute: endMinutes % 60,
                    );
                  }
                });
              },
            ),
          ),
        ),
        const SizedBox(height: 32),

        // Start Time
        Text(
          "What time do you want to start?",
          style: AppStyles.bodyBold(color: Colors.white),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            Analytics.trackCustomEvent('onboarding_start_time_select', 'other',
                metadata: {
                  'step': 4,
                });
            _selectStartTime(context);
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[700]!),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time, color: Colors.grey[400], size: 20),
                const SizedBox(width: 12),
                Text(
                  startTime != null
                      ? startTime!.format(context)
                      : "Select start time",
                  style: AppStyles.body(
                      color:
                          startTime != null ? Colors.white : Colors.grey[400]!),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // End Time (calculated automatically)
        if (startTime != null && selectedHours != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.grey[800],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[600]!),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time, color: Colors.grey[400], size: 20),
                const SizedBox(width: 12),
                Text(
                  "End time: ${_calculateEndTime()}",
                  style: AppStyles.body(color: Colors.grey[300]!),
                ),
              ],
            ),
          ),

        const Spacer(),
        _buildNavigationButtons(),
      ],
    );
  }

  Widget _buildSpecificsStep() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Specific Requests
          Container(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Anything specific you'd like to include?",
                  style: AppStyles.bodyBold(color: Colors.white),
                ),
                const SizedBox(height: 8),
                TextField(
                  maxLines: 3,
                  onChanged: (value) => specificRequests = value,
                  style: AppStyles.body(color: Colors.white),
                  decoration: InputDecoration(
                    hintText:
                        "e.g., museums, restaurants, outdoor activities...",
                    hintStyle: AppStyles.body(color: Colors.grey[400]!),
                    filled: true,
                    fillColor: Colors.grey[900],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[700]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[700]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Avoid Requests
          Container(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Anything you'd like to avoid?",
                  style: AppStyles.bodyBold(color: Colors.white),
                ),
                const SizedBox(height: 8),
                TextField(
                  maxLines: 3,
                  onChanged: (value) => avoidRequests = value,
                  style: AppStyles.body(color: Colors.white),
                  decoration: InputDecoration(
                    hintText:
                        "e.g., loud places, car-only spots, crowded areas...",
                    hintStyle: AppStyles.body(color: Colors.grey[400]!),
                    filled: true,
                    fillColor: Colors.grey[900],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[700]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[700]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildSignUpStep() {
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
              title: "Email",
              controller: controller.emailController.value,
              obscureText: false,
              required: false,
              inputType: TextInputType.emailAddress,
              validator: Validators.validateEmail),
          const SizedBox(
            height: 15,
          ),
          inputField(
              context: context,
              prefixText: true,
              required: false,
              title: "Phone Number (Optional)",
              controller: controller.phoneNumberController.value,
              obscureText: false,
              inputType: TextInputType.phone,
              validator: (v) => Validators.phoneValidation(v, required: false)),
          SizedBox(
            height: 30,
          ),
          const Spacer(),
          _buildNavigationButtons(isSignUpStep: true),
        ],
      ),
    ));
  }

  Widget _buildOtpVerificationStep(context) {
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isOtpSent) ...[
            Text(
              "We need to verify your contact information to save your preferences.",
              style: AppStyles.body(color: ColorConsts.kBodyTextColor),
            ),
            const SizedBox(height: 30),
            Container(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _sendOtp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  "Send Verification Code",
                  style: AppStyles.bodyBold(color: Colors.black),
                ),
              ),
            ),
          ] else ...[
            Text(
              "Enter the verification code sent to ${_getContactMethod()}",
              style: AppStyles.body(color: ColorConsts.kBodyTextColor),
            ),
            const SizedBox(height: 20),
            inputField(
              context: context,
              title: "Verification Code",
              controller: controller.otpController.value,
              obscureText: false,
              inputType: TextInputType.number,
              validator: (value) {
                if (value.isEmpty) {
                  return "Please enter the verification code";
                }
                if (value.length < 4) {
                  return "Please enter a valid verification code";
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _resendOtp,
              child: Text(
                "Didn't receive the code? Resend",
                style: AppStyles.body(color: ColorConsts.blueColor),
              ),
            ),
          ],
          const Spacer(),
          if (isOtpSent)
            _buildNavigationButtons(isLastStep: true)
          else
            _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons(
      {bool isLastStep = false, bool isSignUpStep = false}) {
    // For logged-in users, step 5 is the last step
    bool isLoggedInLastStep =
        authController.isLoggedIn.value && currentStep == 5;

    return Container(
      width: double.infinity,
      child: Row(
        children: [
          if (currentStep > 1)
            Expanded(
              child: ElevatedButton(
                onPressed: _handlePrevious,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: ColorConsts.kHeadingsAndLogosColor,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: const BorderSide(color: ColorConsts.kBodyTextColor),
                  ),
                ),
                child: Text(
                  "Previous",
                  style: AppStyles.bodyBold(),
                ),
              ),
            ),
          if (currentStep > 1) const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: isLastStep
                  ? () => _handleSubmit(context)
                  : isLoggedInLastStep
                      ? () => _handleSubmitForLoggedInUser(context)
                      : isSignUpStep
                          ? () => _handleSignUp(context)
                          : _handleNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[300],
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Text(
                isLastStep
                    ? "Verify & Save"
                    : isLoggedInLastStep
                        ? "Save Preferences"
                        : isSignUpStep
                            ? "Send Code"
                            : "Continue",
                style: AppStyles.bodyBold(color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectStartTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: startTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: ColorConsts.blueColor,
              onPrimary: Colors.white,
              surface: Colors.grey[900]!,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != startTime) {
      Analytics.trackCustomEvent('onboarding_start_time_set', 'other',
          metadata: {
            'start_time': '${picked.hour}:${picked.minute}',
            'step': 4,
          });
      setState(() {
        startTime = picked;
        // Calculate end time automatically
        if (selectedHours != null) {
          final startMinutes = picked.hour * 60 + picked.minute;
          final endMinutes = startMinutes + (selectedHours! * 60);
          endTime = TimeOfDay(
            hour: (endMinutes ~/ 60) % 24,
            minute: endMinutes % 60,
          );
        }
      });
    }
  }

  String _calculateEndTime() {
    if (startTime != null && selectedHours != null) {
      final startMinutes = startTime!.hour * 60 + startTime!.minute;
      final endMinutes = startMinutes + (selectedHours! * 60);
      final endTimeCalculated = TimeOfDay(
        hour: (endMinutes ~/ 60) % 24,
        minute: endMinutes % 60,
      );
      return endTimeCalculated.format(context);
    }
    return "";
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
        return "What would you like to do?";
      case 2:
        return "What's your budget like?";
      case 3:
        return "Who are you with?";
      case 4:
        return "How many hours?";
      case 5:
        return "Add any specifics";
      case 6:
        return authController.isLoggedIn.value
            ? "Preferences Saved Successfully"
            : "Sign Up to Save Your Preferences";
      case 7:
        return "Verify Your Contact";
      default:
        return "";
    }
  }

  String _getStepBody() {
    switch (currentStep) {
      case 1:
        return "This determines your mood";
      case 2:
        return "How much are you planning to spend per day?";
      case 3:
        return "Who will be joining you?";
      case 4:
        return "This will determine if you want to do 1 thing or multiple";
      case 5:
        return "Place to eat, place to view, or anything you'd like us to skip";
      case 6:
        return authController.isLoggedIn.value
            ? "Your preferences have been saved successfully. You'll now receive personalized recommendations based on your preferences."
            : "Enter your details to save your preferences";
      case 7:
        return "We'll send you a verification code";
      default:
        return "";
    }
  }

  void _handleNext() {
    // Validate each step before proceeding
    String? validationError = _validateCurrentStep();
    if (validationError != null) {
      showSnackBar(validationError, false, context);
      return;
    }

    // If user is logged in, skip signup and OTP steps (6 and 7)
    int maxStep = authController.isLoggedIn.value ? 5 : 6;

    if (currentStep < maxStep) {
      setState(() {
        currentStep++;
      });
    } else if (authController.isLoggedIn.value && currentStep == 5) {
      // If logged in and on step 5, proceed to submit directly
      _handleSubmitForLoggedInUser(context);
    }
  }

  String? _validateCurrentStep() {
    switch (currentStep) {
      case 1:
        if (selectedMood == null) {
          return "Please select what you'd like to do";
        }
        break;
      case 2:
        if (selectedBudget == null) {
          return "Please select your budget range";
        }
        break;
      case 3:
        if (selectedCompanion == null) {
          return "Please select who you're with";
        }
        break;
      case 4:
        if (selectedHours == null) {
          return "Please select how many hours you have";
        }
        if (startTime == null) {
          return "Please select your start time";
        }
        break;
      case 5:
        // Optional step, no validation required
        break;
      case 6:
        // Validate that at least email or phone is provided
        if (controller.emailController.value.text.trim().isEmpty &&
            controller.phoneNumberController.value.text.trim().isEmpty) {
          return "Please provide either an email or phone number";
        }
        break;
    }
    return null;
  }

  void _handlePrevious() {
    // Track step navigation
    try {
      Analytics.trackCustomEvent('onboarding_step_navigation', 'other',
          metadata: {
            'from_step': currentStep,
            'to_step': currentStep - 1,
            'action': 'step_back',
          });
    } catch (e) {
      print('Error tracking step navigation: $e');
    }

    // If user is on OTP verification step (step 7), restart from step 1
    if (currentStep == 7) {
      _restartFromStepOne();
      return;
    }

    if (currentStep > 1) {
      setState(() {
        currentStep--;
      });
    }
  }

  void _restartFromStepOne() {
    // Track onboarding restart
    try {
      Analytics.trackCustomEvent('onboarding_restarted', 'other', metadata: {
        'restart_step': currentStep,
        'action': 'onboarding_restarted',
        'reason': 'otp_verification_restart',
      });
    } catch (e) {
      print('Error tracking onboarding restart: $e');
    }

    setState(() {
      // Reset to step 1
      currentStep = 1;

      // Clear all form data
      selectedMood = null;
      selectedBudget = null;
      selectedCompanion = null;
      selectedHours = null;
      startTime = null;
      endTime = null;
      specificRequests = '';
      avoidRequests = '';
      selectedCategory.value = null;

      // Clear controllers
      controller.nameController.value.clear();
      controller.emailController.value.clear();
      controller.phoneNumberController.value.clear();
      controller.otpController.value.clear();

      // Reset OTP state
      isOtpSent = false;
      isVerifyingOtp = false;
    });

    showSnackBar(
        "Restarted from beginning. Please fill in your preferences again.",
        true,
        context);
  }

  void _handleSubmit(context) async {
    // Validate OTP first
    if (controller.otpController.value.text.trim().isEmpty) {
      showSnackBar("Please enter the verification code", false, context);
      return;
    }

    try {
      EasyLoading.show(status: LoadingMessage.savingPreferences);
      // Show loading
      showSnackBar("Verifying code...", true, context);

      // Verify OTP using new API
      String email = controller.emailController.value.text.trim();
      if (email.isNotEmpty) {
        final otpResponse = await ItineraryServices.verifyOtpOnboarding(
          email: email,
          otp: controller.otpController.value.text.trim(),
        );

        if (otpResponse.statusCode == 200) {
          if (!mounted) return;

          Map<String, dynamic> data = json.decode(otpResponse.body);

          // Auto-login with received tokens
          if (data['tokens'] != null) {
            await Auth.autoLogin(
                data['tokens']['access'], data['tokens']['refresh'], context);
          }

          if (!mounted) return;
          setState(() {
            currentStep = 8; // Success step
          });

          // Track successful onboarding completion
          try {
            Analytics.trackCustomEvent('onboarding_completed', 'other',
                metadata: {
                  'completion_method': 'email_verification',
                  'user_type': 'new_user',
                  'total_steps': 8,
                  'final_preferences': _getFinalPreferences(),
                  'action': 'onboarding_completed',
                });
          } catch (e) {
            print('Error tracking onboarding completion: $e');
          }

          if (mounted) {
            try {
              showSnackBar(
                  "Email verified successfully! Your preferences have been saved.",
                  true,
                  context);
            } catch (e) {
              // Navigator might be locked, ignore snackbar error
              print('Error showing snackbar: $e');
            }
          }

          // Navigate after a brief delay to show success
          Future.delayed(Duration(seconds: 2), () {
            if (mounted && context.mounted) {
              GoRouter.of(context).replace(
                  '/${AppRoutes.myItinerariesScreen}?${DateTime.now().millisecondsSinceEpoch}');
            }
          });
        } else {
          // Handle OTP verification error
          if (!mounted) return;
          String errorMessage = "Invalid verification code. Please try again.";
          try {
            Map<String, dynamic> errorData = json.decode(otpResponse.body);
            if (errorData.containsKey('message')) {
              errorMessage = errorData['message'];
            } else if (errorData.containsKey('error')) {
              errorMessage = errorData['error'];
            }
          } catch (e) {
            // Use default error message if parsing fails
          }
          if (mounted) {
            try {
              showSnackBar(errorMessage, false, context);
            } catch (e) {
              print('Error showing snackbar: $e');
            }
          }
        }
      } else {
        if (mounted) {
          try {
            showSnackBar("Email is required for verification", false, context);
          } catch (e) {
            print('Error showing snackbar: $e');
          }
        }
      }
    } catch (e) {
      // Handle network or other errors
      if (mounted) {
        try {
          showSnackBar(
              "An error occurred. Please check your connection and try again.",
              false,
              context);
        } catch (e2) {
          print('Error showing snackbar: $e2');
        }
      }
      print("Error in _handleSubmit: $e");
    } finally {
      if (mounted) {
        EasyLoading.dismiss();
      }
    }
  }

  void _handleSubmitForLoggedInUser(context) async {
    try {
      EasyLoading.show(status: LoadingMessage.savingPreferences);
      // Show loading
      showSnackBar("Saving your preferences...", true, context);

      // Call the itinerary creation API for logged-in users
      final response = await ItineraryServices.createItinerary(
        customerEmail: authController.getUserEmail,
        name: authController
            .getUsername, // User is already logged in, no need to collect name
        phone: authController
            .getPhone, // User is already logged in, no need to collect phone
        category: 1,
        action: selectedMood,
        budget: selectedBudget,
        startTime: startTime != null
            ? "${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}:00"
            : null,
        endTime: endTime != null
            ? "${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}:00"
            : null,
        duration: selectedHours,
        spacificInstructions:
            specificRequests.isNotEmpty ? specificRequests : null,
        caution: avoidRequests.isNotEmpty ? avoidRequests : null,
        withWho: selectedCompanion,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;

        var responseData = json.decode(response.body);

        setState(() {
          currentStep = 9; // Success step
        });

        if (mounted) {
          try {
            showSnackBar("Preferences saved successfully!", true, context);
          } catch (e) {
            print('Error showing snackbar: $e');
          }
        }

        // Navigate after a brief delay to show success
        Future.delayed(Duration(seconds: 2), () {
          if (mounted && context.mounted) {
            if (responseData['itinerary'] != null) {
              Get.find<ItineraryController>().fetchItineraries();
              GoRouter.of(context).replace(
                  '/${AppRoutes.myItinerariesScreen}/${AppRoutes.viewItineraryScreen}/${responseData['itinerary']['id']}');
            } else {
              GoRouter.of(context).replace(
                  '/${AppRoutes.myItinerariesScreen}/?${DateTime.now().millisecondsSinceEpoch}');
            }
          }
        });
      } else {
        // Handle API error
        if (!mounted) return;
        String errorMessage = "Failed to save preferences. Please try again.";
        try {
          Map<String, dynamic> errorData = json.decode(response.body);
          if (errorData.containsKey('message')) {
            errorMessage = errorData['message'];
          }
        } catch (e) {
          // Use default error message if parsing fails
        }
        if (mounted) {
          try {
            showSnackBar(errorMessage, false, context);
          } catch (e) {
            print('Error showing snackbar: $e');
          }
        }
      }
    } catch (e) {
      // Handle network or other errors
      if (mounted) {
        try {
          showSnackBar(
              "An error occurred. Please check your connection and try again.",
              false,
              context);
        } catch (e2) {
          print('Error showing snackbar: $e2');
        }
      }
      print("Error in _handleSubmitForLoggedInUser: $e");
    } finally {
      if (mounted) {
        EasyLoading.dismiss();
      }
    }
  }

  void _handleSignUp(context) async {
    // Validate form
    if (!formKey1.currentState!.validate()) {
      return;
    }

    // Validate that at least email or phone is provided
    if (controller.emailController.value.text.trim().isEmpty &&
        controller.phoneNumberController.value.text.trim().isEmpty) {
      showSnackBar(
          "Please provide either an email or phone number", false, context);
      return;
    }

    try {
      EasyLoading.show(status: LoadingMessage.savingPreferences);
      // Show loading
      showSnackBar("Processing your preferences...", true, context);

      // Call onboarding API
      final response = await ItineraryServices.createItinerary(
        customerEmail: controller.emailController.value.text.trim(),
        name: controller.nameController.value.text.trim().isNotEmpty
            ? controller.nameController.value.text.trim()
            : null,
        phone: controller.phoneNumberController.value.text.trim().isNotEmpty
            ? controller.phoneNumberController.value.text.trim()
            : null,
        category: 1,
        action: selectedMood,
        budget: selectedBudget,
        startTime: startTime != null
            ? "${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}:00"
            : null,
        endTime: endTime != null
            ? "${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}:00"
            : null,
        duration: selectedHours,
        spacificInstructions:
            specificRequests.isNotEmpty ? specificRequests : null,
        caution: avoidRequests.isNotEmpty ? avoidRequests : null,
        withWho: selectedCompanion,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;

        Map<String, dynamic> data = json.decode(response.body);

        if (data['new_user'] == true) {
          // New user - needs OTP verification
          setState(() {
            currentStep = 7;
            isOtpSent = true; // Mark OTP as sent since API already sent it
          });
          if (mounted) {
            try {
              showSnackBar(
                  "Account created! Please verify your email with the OTP sent.",
                  true,
                  context);
            } catch (e) {
              print('Error showing snackbar: $e');
            }
          }
        } else {
          // Existing user - has immediate tokens
          if (data['tokens'] != null) {
            await Auth.autoLogin(
                data['tokens']['access'], data['tokens']['refresh'], context);

            if (!mounted) return;
            setState(() {
              currentStep = 8;
            });

            // Track existing user onboarding completion
            try {
              Analytics.trackCustomEvent('onboarding_completed', 'other',
                  metadata: {
                    'completion_method': 'existing_user',
                    'user_type': 'existing_user',
                    'total_steps': 7,
                    'final_preferences': _getFinalPreferences(),
                    'action': 'onboarding_completed',
                  });
            } catch (e) {
              print('Error tracking existing user onboarding completion: $e');
            }

            if (mounted) {
              try {
                showSnackBar(
                    "Preferences updated successfully!", true, context);
              } catch (e) {
                print('Error showing snackbar: $e');
              }
            }

            // Navigate after a brief delay to show success
            Future.delayed(Duration(seconds: 2), () {
              if (mounted && context.mounted) {
                GoRouter.of(context).replace(
                    '/${AppRoutes.myItinerariesScreen}?${DateTime.now().millisecondsSinceEpoch}');
              }
            });
          }
        }
      } else {
        // Handle API error
        if (!mounted) return;
        String errorMessage = "Failed to save preferences. Please try again.";
        try {
          Map<String, dynamic> errorData = json.decode(response.body);
          if (errorData.containsKey('message')) {
            errorMessage = errorData['message'];
          }
        } catch (e) {
          // Use default error message if parsing fails
        }
        if (mounted) {
          try {
            showSnackBar(errorMessage, false, context);
          } catch (e) {
            print('Error showing snackbar: $e');
          }
        }
      }
    } catch (e) {
      // Handle network or other errors
      if (mounted) {
        try {
          showSnackBar(
              "An error occurred. Please check your connection and try again.",
              false,
              context);
        } catch (e2) {
          print('Error showing snackbar: $e2');
        }
      }
      print("Error in _handleSignUp: $e");
    } finally {
      if (mounted) {
        EasyLoading.dismiss();
      }
    }
  }

  void _sendOtp() async {
    try {
      // Track OTP send attempt
      Analytics.trackCustomEvent('onboarding_otp_sent', 'other', metadata: {
        'contact_method': _getContactMethod(),
        'action': 'otp_sent',
      });

      // Since the onboarding API already sent the OTP for new users,
      // we just need to mark it as sent
      setState(() {
        isOtpSent = true;
      });
      showSnackBar("Verification code sent to your email", true, context);
    } catch (e) {
      showSnackBar("Failed to send verification code. Please try again.", false,
          context);
      print("Error sending OTP: $e");
    }
  }

  void _resendOtp() async {
    try {
      String email = controller.emailController.value.text.trim();
      if (email.isNotEmpty) {
        // Track OTP resend
        Analytics.trackCustomEvent('onboarding_otp_resend', 'other', metadata: {
          'contact_method': email,
          'action': 'otp_resend',
        });

        await controller.resendOTP();
        showSnackBar("Verification code resent", true, context);
      }
    } catch (e) {
      showSnackBar("Failed to resend verification code", false, context);
      print("Error resending OTP: $e");
    }
  }

  String _getContactMethod() {
    String email = controller.emailController.value.text.trim();
    String phone = controller.phoneNumberController.value.text.trim();

    if (email.isNotEmpty) {
      return email;
    } else if (phone.isNotEmpty) {
      return phone;
    }
    return "";
  }

  Map<String, dynamic> _getStepData() {
    switch (currentStep) {
      case 1:
        return {'mood': selectedMood};
      case 2:
        return {'budget': selectedBudget};
      case 3:
        return {'companion': selectedCompanion};
      case 4:
        return {
          'hours': selectedHours,
          'start_time': startTime?.format(context),
          'end_time': endTime?.format(context),
        };
      case 5:
        return {
          'specific_requests': specificRequests,
          'avoid_requests': avoidRequests,
        };
      case 6:
        return {
          'selected_categories': selectedCategory
              .map((cat) => {
                    'id': cat?.id,
                    'name': cat?.name,
                  })
              .toList(),
          'category_count': selectedCategory,
        };
      case 7:
        return {
          'name': controller.nameController.value.text.trim(),
          'email': controller.emailController.value.text.trim(),
          'phone': controller.phoneNumberController.value.text.trim(),
        };
      default:
        return {};
    }
  }

  Map<String, dynamic> _getFinalPreferences() {
    return {
      'mood': selectedMood,
      'budget': selectedBudget,
      'companion': selectedCompanion,
      'hours': selectedHours,
      'start_time': startTime?.format(context),
      'end_time': endTime?.format(context),
      'specific_requests': specificRequests,
      'avoid_requests': avoidRequests,
      'selected_categories': selectedCategory
          .map((cat) => {
                'id': cat?.id,
                'name': cat?.name,
              })
          .toList(),
      'category_count': selectedCategory,
      'name': controller.nameController.value.text.trim(),
      'email': controller.emailController.value.text.trim(),
      'phone': controller.phoneNumberController.value.text.trim(),
    };
  }
}

IconData getMoodIcon(String mood) {
  switch (mood) {
    case 'Relaxation':
      return Icons.spa;
    case 'Adventure':
      return Icons.hiking;
    case 'Family':
      return Icons.family_restroom;
    case 'Sightseeing':
      return Icons.camera_alt;
    case 'Exploring':
      return Icons.explore;
    case 'Date':
      return Icons.favorite;
    case 'Sports':
      return Icons.sports_soccer;
    case 'Food':
      return Icons.restaurant;
    case 'Shopping':
      return Icons.shopping_bag;
    default:
      return Icons.help;
  }
}
