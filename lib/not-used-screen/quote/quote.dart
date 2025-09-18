import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/backend/add-services.dart';
import 'package:nyoko/not-used-screen/bookings/booking-detail/widgets/create-booking-widgets.dart';
import 'package:nyoko/not-used-screen/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/not-used-screen/bookings/create-booking/widgets/create-reused-web-widgets.dart';
import 'package:nyoko/not-used-screen/bookings/create-booking/widgets/timerangepick.dart';
import 'package:nyoko/not-used-screen/homescreen/controller/old_home_controller.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/models/quote.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/not-used-screen/quote/select_location_screen.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';

class RequestQuoteScreen extends StatefulWidget {
  const RequestQuoteScreen({super.key});

  @override
  State<RequestQuoteScreen> createState() => _RequestQuoteScreenState();
}

class _RequestQuoteScreenState extends State<RequestQuoteScreen> {
  final OldHomeController controller = Get.put(OldHomeController());
  final AuthController authController = Get.find<AuthController>();
  CreateBookingController createBookingController =
      Get.put(CreateBookingController());

  int currentStep = 0;
  int? selectedCategoryIndex;
  String _selectedLocation = '';
  DateTime? _selectedDate;
  Duration? _selectedDuration;
  String _email = '';
  String _phone = '';
  String _verificationCode = '';
  int _resendSeconds = 60;
  bool _isResending = false;
  bool _isLoading = false;
  bool _isVerifying = false;
  bool _showOtpVerification = false;
  String _pendingEmail = '';
  bool _showSuccess = false;
  LatLng? _selectedLatLng;
  String _errorMessage = '';
  String _errorType = 'error';
  String _usageType = 'Personal';
  final TextEditingController _additionalDescriptionController =
      TextEditingController();

  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final List<String> stepTitlesAll = [
    'What',
    'Where',
    'When',
    'Contact',
    'Verify',
  ];
  final List<String> stepSubtitlesAll = [
    'Select the type of photography service',
    'Choose your shoot location',
    'Pick your preferred date and time',
    'How can we contact you?',
    'Enter the code sent to your email',
  ];
  final List<String> stepTitlesLoggedIn = [
    'What',
    'Where',
    'When',
  ];
  final List<String> stepSubtitlesLoggedIn = [
    'Select the type of photography service',
    'Choose your shoot location',
    'Pick your preferred date and time',
  ];

  bool get isLoggedIn => authController.isUserLoggedIn;

  void _startResendTimer() {
    setState(() {
      _resendSeconds = 60;
      _isResending = true;
    });
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (_resendSeconds > 1) {
        setState(() {
          _resendSeconds--;
        });
        return true;
      } else {
        setState(() {
          _isResending = false;
          _resendSeconds = 0;
        });
        return false;
      }
    });
  }

  // integrate with backend
  Future<void> _createQuote() async {
    setState(() => _isLoading = true);
    try {
      String email;
      String phoneNumber;
      if (isLoggedIn) {
        await Auth.me(); // refresh user info
        final storage = LocalStorage('nyoko');
        await storage.ready;
        email = storage.getItem('email') ?? '';
        final dynamic storedPhone = storage.getItem('phone');
        phoneNumber = storedPhone is String && storedPhone.isNotEmpty
            ? storedPhone
            : '+9744444444';
      } else {
        email = _emailController.text;
        phoneNumber = _phoneController.text;
      }
      final startDate = _selectedDate;
      final endDate =
          startDate?.add(Duration(hours: _selectedDuration!.inHours));
      final quote = CreateQuoteModel(
        category: controller.categories[selectedCategoryIndex!].id,
        customerEmail: email,
        phoneNumber: phoneNumber,
        startDate: startDate?.toIso8601String(),
        endDate: endDate?.toIso8601String(),
        location: createBookingController.location.value,
        lat: createBookingController.myLocation.value.latitude.toString(),
        lng: createBookingController.myLocation.value.longitude.toString(),
        description: _additionalDescriptionController.text,
        isBusiness: _usageType == 'Business' ? true : false,
      );
      Map<String, dynamic> response =
          await AddServices().createQuote(quote, isLoggedIn);
      setState(() => _isLoading = false);
      debugPrint(response.toString());
      if (response['status'] == 201) {
        if (isLoggedIn) {
          _showSuccessScreen();
        } else if (response['new_user'] == true) {
          setState(() {
            _showOtpVerification = true;
            _pendingEmail = email;
          });
        } else {
          _showSuccessScreen();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Failed to send quote. Please try again.')),
          );
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  void _showSuccessScreen() {
    setState(() {
      _showSuccess = true;
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _verifyOtp() async {
    setState(() {
      _isVerifying = true;
      _errorMessage = '';
    });
    try {
      String? result =
          await Auth.verifyEmail(_pendingEmail, _codeController.text);
      if (result == 'success') {
        _showSuccessScreen();
      } else {
        setState(() {
          _errorMessage = result ?? "Verification failed.";
          _errorType = 'error';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Invalid OTP. Please try again.';
        _errorType = 'error';
      });
    } finally {
      setState(() {
        _isVerifying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final stepTitles =
        isLoggedIn ? stepTitlesLoggedIn : stepTitlesAll.sublist(0, 4);
    final stepSubtitles =
        isLoggedIn ? stepSubtitlesLoggedIn : stepSubtitlesAll.sublist(0, 4);
    final totalSteps = stepTitles.length;
    if (_showSuccess) {
      return const Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_rounded,
                  color: ColorConsts.kHighlightColor, size: 80),
              SizedBox(height: 24),
              Text(
                'Request Sent!',
                style: TextStyle(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Your quote request has been submitted successfully.',
                style: TextStyle(
                  color: ColorConsts.kBodyTextColor,
                  fontSize: 18,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    if (_showOtpVerification) {
      return Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          backgroundColor: ColorConsts.kBackgroundColor,
          title: const Text('OTP Verification'),
        ),
        backgroundColor: ColorConsts.kBackgroundColor,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildOtpVerificationWidget(),
          ),
        ),
      );
    }
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorConsts.kBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar with back and title
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 20,
                          color: ColorConsts.kHeadingsAndLogosColor,
                        ),
                        onPressed: () {
                          Navigator.of(context).maybePop();
                        },
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Create New Request',
                        style: TextStyle(
                          color: ColorConsts.kHeadingsAndLogosColor,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // Progress bar
              LinearProgressIndicator(
                value: (currentStep + 1) / totalSteps,
                backgroundColor: ColorConsts.kCardsColor,
                valueColor: const AlwaysStoppedAnimation<Color>(
                    ColorConsts.kHighlightColor),
                minHeight: 6,
                borderRadius: BorderRadius.circular(6),
              ),
              const SizedBox(height: 18),
              // Step title and subtitle
              Text(
                stepTitles[currentStep],
                style: const TextStyle(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                stepSubtitles[currentStep],
                style: const TextStyle(
                  color: ColorConsts.kBodyTextColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 20),
              // Step content
              // _buildStepContent(totalSteps)
            ],
          ),
        ),
      ),
    );
  }

  // Step 1: Category selection
  Widget _buildStep1(int totalSteps) {
    return Obx(() {
      if (controller.categories.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'What type of photography service do you need?',
            style: TextStyle(
              color: ColorConsts.kTextColor,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 5),
          DropdownButtonFormField<int>(
            value: selectedCategoryIndex,
            dropdownColor: ColorConsts.kCardsColor,
            decoration: InputDecoration(
              filled: true,
              fillColor: ColorConsts.kCardsColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            ),
            hint: const Text(
              'Select a category',
              style: TextStyle(color: ColorConsts.kBodyTextColor, fontSize: 12),
            ),
            style: const TextStyle(color: ColorConsts.kTextColor, fontSize: 12),
            icon: const Icon(Icons.keyboard_arrow_down_rounded,
                color: ColorConsts.kTextColor),
            items: List.generate(controller.categories.length, (index) {
              final cat = controller.categories[index];
              return DropdownMenuItem<int>(
                value: index,
                child: Text(cat.name!),
              );
            }),
            onChanged: (val) {
              setState(() {
                selectedCategoryIndex = val;
              });
            },
            validator: (val) => val == null ? 'Required' : null,
          ),
          const SizedBox(height: 20),

          // Business/Personal Toggle
          Text(
            'Is this for business or personal use?',
            style: TextStyle(
              color: ColorConsts.kTextColor,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: Icon(Icons.business,
                      color: _usageType == 'Business'
                          ? ColorConsts.kHighlightColor
                          : ColorConsts.kTextColor),
                  label: Text('Business',
                      style: TextStyle(
                          fontSize: 12,
                          color: _usageType == 'Business'
                              ? ColorConsts.kHighlightColor
                              : ColorConsts.kTextColor)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                        color: _usageType == 'Business'
                            ? ColorConsts.kHighlightColor
                            : ColorConsts.kCardsColor,
                        width: 2),
                    backgroundColor: _usageType == 'Business'
                        ? ColorConsts.kCardsColor.withOpacity(0.15)
                        : Colors.transparent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    setState(() {
                      _usageType = 'Business';
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  icon: Icon(Icons.person,
                      color: _usageType == 'Personal'
                          ? ColorConsts.kHighlightColor
                          : ColorConsts.kTextColor),
                  label: Text('Personal',
                      style: TextStyle(
                          fontSize: 12,
                          color: _usageType == 'Personal'
                              ? ColorConsts.kHighlightColor
                              : ColorConsts.kTextColor)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                        color: _usageType == 'Personal'
                            ? ColorConsts.kHighlightColor
                            : ColorConsts.kCardsColor,
                        width: 2),
                    backgroundColor: _usageType == 'Personal'
                        ? ColorConsts.kCardsColor.withOpacity(0.15)
                        : Colors.transparent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    setState(() {
                      _usageType = 'Personal';
                    });
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Additional Description
          Text(
            'Additional Description (Optional)',
            style: TextStyle(
              color: ColorConsts.kTextColor,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _additionalDescriptionController,
            maxLines: 3,
            maxLength: 500,
            style: TextStyle(color: ColorConsts.kTextColor, fontSize: 15),
            decoration: InputDecoration(
              hintText: 'Tell us more about your photography needs...',
              hintStyle:
                  TextStyle(color: ColorConsts.kBodyTextColor, fontSize: 12),
              filled: true,
              fillColor: ColorConsts.kCardsColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Share any specific requirements, preferences, or details about your photography needs',
            style: TextStyle(
              color: ColorConsts.kBodyTextColor,
              fontSize: 13,
            ),
          ),
          const Spacer(),

          _StepperButtons(
            currentStep: currentStep,
            canGoNext: !_isLoading &&
                (selectedCategoryIndex != null || currentStep > 0),
            onBack: _isLoading
                ? null
                : () {
                    setState(() {
                      if (currentStep > 0) currentStep--;
                    });
                  },
            onNext: _isLoading
                ? null
                : () {
                    setState(() {
                      if (currentStep < totalSteps - 1) currentStep++;
                    });
                  },
          ),
        ],
      );
    });
  }

  // Step 2: Location
  Widget _buildStep2(int totalSteps) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Where would you like the shoot to take place?',
          style: TextStyle(
            color: ColorConsts.kTextColor,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () async {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => MapScreen(
                        myLocation: createBookingController.myLocation.value,
                        isMapDragged:
                            createBookingController.location.value == ""
                                ? true
                                : false,
                        location: createBookingController.location.value,
                        onLocationSelected: (value, _myLocation) {
                          String lat = _myLocation.latitude.toString();
                          String lng = _myLocation.longitude.toString();
                          createBookingController.location.value = value;
                          createBookingController.myLocation.value = LatLng(
                              double.parse(
                                  lat.length > 9 ? lat.substring(0, 9) : lat),
                              double.parse(
                                  lng.length > 9 ? lng.substring(0, 9) : lng));
                        })));
          },
          child: Container(
            decoration: BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
            child: Obx(
              () => Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      color: ColorConsts.kBodyTextColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      createBookingController.location.value.isEmpty
                          ? 'Tap to pick a location on map'
                          : createBookingController.location.value,
                      style: TextStyle(
                        color: createBookingController.location.value.isEmpty
                            ? ColorConsts.kBodyTextColor
                            : ColorConsts.kTextColor,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right,
                      color: ColorConsts.kBodyTextColor),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Spacer(),
        _StepperButtons(
          currentStep: currentStep,
          canGoNext: true,
          onBack: _isLoading
              ? null
              : () {
                  setState(() {
                    if (currentStep > 0) currentStep--;
                  });
                },
          onNext: _isLoading
              ? null
              : () {
                  setState(() {
                    if (currentStep < totalSteps - 1) currentStep++;
                  });
                },
        ),
      ],
    );
  }

  // Step 3: Date & Duration
  Widget _buildStep3(int totalSteps) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'When would you like the shoot?',
          style: TextStyle(
            color: ColorConsts.kBodyTextColor,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () async {
            DateTime? picked = await showDatePicker(
              context: context,
              initialDate: _selectedDate ?? DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
              builder: (context, child) {
                return Theme(
                  data: ThemeData.dark().copyWith(
                    colorScheme: const ColorScheme.dark(
                      primary: ColorConsts.kHighlightColor,
                      onPrimary: ColorConsts.kTextColor,
                      surface: ColorConsts.kCardsColor,
                      onSurface: ColorConsts.kTextColor,
                    ),
                    dialogBackgroundColor: ColorConsts.kBackgroundColor,
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) {
              setState(() {
                _selectedDate = picked;
                _selectedDuration = null;
              });
            }
          },
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: ColorConsts.kBodyTextColor.withOpacity(0.2)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    color: ColorConsts.kBodyTextColor, size: 20),
                const SizedBox(width: 10),
                Text(
                  _selectedDate != null
                      ? "${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.year}"
                      : 'Select Date',
                  style: TextStyle(
                    color: _selectedDate != null
                        ? ColorConsts.kTextColor
                        : ColorConsts.kBodyTextColor,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'How long do you need?',
          style: TextStyle(
            color: ColorConsts.kBodyTextColor,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () async {
            if (_selectedDate == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please select a date first.')),
              );
              return;
            }
            await showDialog(
              context: context,
              builder: (context) {
                return TimeRangePickCustom(
                  isWeb: false,
                  selectedDate: _selectedDate!,
                  busyHours: [], // You can pass busy hours if you have them
                  onDateRangeSelected: (start, end) {
                    setState(() {
                      _selectedDate = start;
                      _selectedDuration = end.difference(start);
                    });
                  },
                );
              },
            );
          },
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: ColorConsts.kBodyTextColor.withOpacity(0.2)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.access_time_outlined,
                    color: ColorConsts.kBodyTextColor, size: 20),
                const SizedBox(width: 10),
                Text(
                  _selectedDuration != null
                      ? _formatDuration(_selectedDuration!)
                      : 'Select Duration',
                  style: TextStyle(
                    color: _selectedDuration != null
                        ? ColorConsts.kTextColor
                        : ColorConsts.kBodyTextColor,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        _StepperButtons(
          currentStep: currentStep,
          canGoNext: true,
          onBack: _isLoading
              ? null
              : () {
                  setState(() {
                    if (currentStep > 0) currentStep--;
                  });
                },
          onNext: _isLoading
              ? null
              : () {
                  if (!isLoggedIn) {
                    setState(() {
                      if (currentStep < totalSteps - 1) currentStep++;
                    });
                  } else {
                    _createQuote();
                  }
                },
        ),
      ],
    );
  }

  // Step 4: Contact Info
  Widget _buildStep4(int totalSteps) {
    return Stack(
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Email Address',
                style: TextStyle(
                  color: ColorConsts.kTextColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailController,
                style: const TextStyle(
                    color: ColorConsts.kTextColor, fontSize: 16),
                onTapOutside: (event) {
                  FocusScope.of(context).unfocus();
                },
                decoration: InputDecoration(
                  hintText: 'Enter your email',
                  hintStyle: const TextStyle(
                      color: ColorConsts.kBodyTextColor, fontSize: 16),
                  filled: true,
                  fillColor: ColorConsts.kCardsColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Email is required';
                  }
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(val)) {
                    return 'Enter a valid email';
                  }
                  return null;
                },
                onChanged: (val) {
                  setState(() {
                    _email = val;
                  });
                },
              ),
              const SizedBox(height: 22),
              const Text(
                'Phone Number',
                style: TextStyle(
                  color: ColorConsts.kTextColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _phoneController,
                style: const TextStyle(
                    color: ColorConsts.kTextColor, fontSize: 16),
                onTapOutside: (event) {
                  FocusScope.of(context).unfocus();
                },
                decoration: InputDecoration(
                  prefix: const Padding(
                    padding: EdgeInsets.only(right: 4),
                    child: Text(
                      '+974',
                      style: TextStyle(
                        color: ColorConsts.kTextColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  hintText: 'Phone Number',
                  hintStyle: const TextStyle(
                      color: ColorConsts.kBodyTextColor, fontSize: 16),
                  filled: true,
                  fillColor: ColorConsts.kCardsColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  counterText: '',
                ),
                keyboardType: TextInputType.number,
                maxLength: 8,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Phone is required';
                  if (!RegExp(r'^[0-9]{8}$').hasMatch(val)) {
                    return 'Enter 8-digit phone number (e.g., 50123521)';
                  }
                  return null;
                },
                onChanged: (val) {
                  setState(() {
                    _phone = val;
                  });
                },
              ),
              const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Text(
                  'Note: Enter your 8-digit phone number (e.g., 50123521)',
                  style: TextStyle(
                    color: ColorConsts.kBodyTextColor,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            color: ColorConsts.kBackgroundColor,
            child: _StepperButtons(
              currentStep: currentStep,
              canGoNext: !_isLoading && _email.isNotEmpty && _phone.length == 8,
              onBack: _isLoading
                  ? null
                  : () {
                      setState(() {
                        if (currentStep > 0) currentStep--;
                      });
                    },
              onNext: _isLoading
                  ? null
                  : () {
                      if (_formKey.currentState?.validate() == true) {
                        _createQuote();
                      }
                    },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpVerificationWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Verify Your Email',
          style: TextStyle(
            color: ColorConsts.kHeadingsAndLogosColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "We've sent a verification code to $_pendingEmail. Please enter it below to complete your request.",
          style: const TextStyle(
            color: ColorConsts.kBodyTextColor,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 18),
        if (_errorMessage.isNotEmpty)
          InfoWidget(
            content: _errorMessage,
            type: _errorType,
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _codeController,
                style: const TextStyle(
                    color: ColorConsts.kTextColor, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Enter verification code',
                  hintStyle: const TextStyle(
                      color: ColorConsts.kBodyTextColor, fontSize: 16),
                  filled: true,
                  fillColor: ColorConsts.kCardsColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                ),
                keyboardType: TextInputType.number,
                onChanged: (val) {
                  setState(() {
                    _verificationCode = val;
                    _errorMessage = '';
                  });
                },
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _verifyOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                minimumSize: const Size(110, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                textStyle:
                    const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
              ),
              child: _isVerifying
                  ? const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.black),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text('Verifying...'),
                      ],
                    )
                  : const Text('Verify'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            TextButton(
              onPressed: _isResending
                  ? null
                  : () async {
                      setState(() {
                        _isResending = true;
                        _resendSeconds = 60;
                      });
                      await Auth.resendActivation(_pendingEmail);
                      Future.doWhile(() async {
                        await Future.delayed(const Duration(seconds: 1));
                        if (_resendSeconds > 1) {
                          setState(() {
                            _resendSeconds--;
                          });
                          return true;
                        } else {
                          setState(() {
                            _isResending = false;
                            _resendSeconds = 0;
                          });
                          return false;
                        }
                      });
                    },
              child: Text(
                  _isResending ? 'Resend in $_resendSeconds s' : 'Resend Code'),
            ),
          ],
        ),
      ],
    );
  }

  // Step content switcher
  Widget _buildStepContent(int totalSteps) {
    // Guard: if currentStep is out of range, reset to last valid step
    if (currentStep >= totalSteps) {
      setState(() {
        currentStep = totalSteps - 1;
      });
      // Show a placeholder while state updates
      return const SizedBox.shrink();
    }
    if (isLoggedIn) {
      switch (currentStep) {
        case 0:
          return _buildStep1(totalSteps);
        case 1:
          return _buildStep2(totalSteps);
        case 2:
          return _buildStep3(totalSteps);
        case 3:
          return _buildStep4(totalSteps);
        default:
          return const SizedBox.shrink();
      }
    } else {
      switch (currentStep) {
        case 0:
          return _buildStep1(totalSteps);
        case 1:
          return _buildStep2(totalSteps);
        case 2:
          return _buildStep3(totalSteps);
        case 3:
          return _buildStep4(totalSteps);
        default:
          return const SizedBox.shrink();
      }
    }
  }

  String _formatDuration(Duration d) {
    if (d.inHours > 0 && d.inMinutes % 60 == 0) {
      return "${d.inHours} hour${d.inHours > 1 ? 's' : ''}";
    } else if (d.inHours > 0) {
      return "${d.inHours}h ${d.inMinutes % 60}m";
    } else {
      return "${d.inMinutes} minutes";
    }
  }
}

class _StepperButtons extends StatelessWidget {
  final int currentStep;
  final bool canGoNext;
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  const _StepperButtons({
    required this.currentStep,
    required this.canGoNext,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (currentStep > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 16),
            child: ElevatedButton(
              onPressed: onBack,
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConsts.kCardsColor,
                foregroundColor: ColorConsts.kTextColor,
                minimumSize: const Size(100, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              child: const Text('Back'),
            ),
          )
        else
          const SizedBox(width: 100),
        Padding(
          padding: const EdgeInsets.only(bottom: 8, top: 16),
          child: ElevatedButton(
            onPressed: canGoNext ? onNext : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              minimumSize: const Size(100, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            child: const Text('Next'),
          ),
        ),
      ],
    );
  }
}

class _DurationPicker extends StatefulWidget {
  final Duration? initialDuration;
  const _DurationPicker({this.initialDuration});

  @override
  State<_DurationPicker> createState() => _DurationPickerState();
}

class _DurationPickerState extends State<_DurationPicker> {
  int hours = 1;
  int minutes = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialDuration != null) {
      hours = widget.initialDuration!.inHours;
      minutes = widget.initialDuration!.inMinutes % 60;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Select Duration',
            style: TextStyle(
              color: ColorConsts.kTextColor,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Hours
              Column(
                children: [
                  const Text('Hours',
                      style: TextStyle(color: ColorConsts.kBodyTextColor)),
                  DropdownButton<int>(
                    value: hours,
                    dropdownColor: ColorConsts.kCardsColor,
                    style: const TextStyle(color: ColorConsts.kTextColor),
                    items: List.generate(13,
                        (i) => DropdownMenuItem(value: i, child: Text('$i'))),
                    onChanged: (val) {
                      setState(() {
                        hours = val!;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(width: 32),
              // Minutes
              Column(
                children: [
                  const Text('Minutes',
                      style: TextStyle(color: ColorConsts.kBodyTextColor)),
                  DropdownButton<int>(
                    value: minutes,
                    dropdownColor: ColorConsts.kCardsColor,
                    style: const TextStyle(color: ColorConsts.kTextColor),
                    items: [0, 15, 30, 45]
                        .map((m) =>
                            DropdownMenuItem(value: m, child: Text('$m')))
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        minutes = val!;
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context)
                  .pop(Duration(hours: hours, minutes: minutes));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorConsts.kHighlightColor,
              foregroundColor: ColorConsts.kTextColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            child: const Text('Select'),
          ),
        ],
      ),
    );
  }
}
