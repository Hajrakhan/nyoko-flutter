import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/parse_error.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/backend/add-services.dart';
import 'package:nyoko/not-used-screen/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/not-used-screen/bookings/create-booking/widgets/select-location-screen.dart';
import 'package:nyoko/not-used-screen/bookings/create-booking/widgets/timerangepick.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/not-used-screen/homescreen/controller/old_home_controller.dart';
import 'package:nyoko/screens/add/add-controller.dart';
import 'package:nyoko/screens/map-screens/controller/map_controller.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/not-used-screen/homescreen/widgets/package_slider_web.dart';
import 'package:nyoko/models/quote.dart';
import 'package:nyoko/models/stepModel.dart';
import 'package:nyoko/screens/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:localstorage/localstorage.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class BooknowScreenMobile extends StatefulWidget {
  final int? locationId;
  const BooknowScreenMobile({super.key, this.locationId});

  @override
  State<BooknowScreenMobile> createState() => _RequestQuoteScreenState();
}

class _RequestQuoteScreenState extends State<BooknowScreenMobile> {
  final AddController controller = Get.put(AddController());
  PageController pageController = PageController();

  final AuthController authController = Get.find<AuthController>();
  CreateBookingController createBookingController =
      Get.put(CreateBookingController());
  final _formKey = GlobalKey<FormState>();

  int currentStep = 0;
  int? selectedCategoryIndex;
  DateTime? _selectedDate;
  Duration? _selectedDuration;
  int? selectedPackageId;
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
  String? phoneError;
  String? emailError;
  String? categoryError;

  List<StepModel> stepsList = [
    StepModel(
      number: 0,
      type: "category",
      title: "What type of service you need?",
      description: "Select the type of photography service",
    ),
    StepModel(
      number: 1,
      type: "date",
      title: "When do you need the service?",
      description: "Pick a date and time for your photography session.",
    ),
    StepModel(
      number: 2,
      type: "location",
      title: "Where do you need the service?",
      description: "Provide the location for your session.",
      h1: "Where do you need the service?",
    ),
    StepModel(
      number: 3,
      type: "package",
      title: "Choose photography package",
      description:
          "Book now and save on our premium travel photography packages. Don't miss this opportunity to preserve your travel story with stunning photos and cinematic video.",
    ),
    StepModel(
      number: 4,
      type: "contact",
      title: "How can we contact you?",
      description:
          "Please provide your mobile number and email so we can reach you regarding your photography session.",
      h1: "",
      b1: "",
      footer:
          "We respect your privacy. Your contact details will only be used for service updates and communication.",
    ),

    // StepModel(
    //   number: 1,
    //   title: "Phone ",
    //   description: "Enter your contact number",
    //   h1: "What's your mobile number?",
    //   b1: "We'll use this to contact you about your photography session",
    //   footer:
    //       "We respect your privacy. Your number will only be used for service updates.",
    // ),
    // StepModel(
    //   number: 2,
    //   title: "Date & Time",
    //   description: "Select date and time",
    //   h1: "When do you need the service?",
    //   b1: "Pick a date and time for your photography session.",
    //   footer: "",
    // ),
    // StepModel(
    //   number: 3,
    //   title: "Location",
    //   description: "Enter location",
    //   h1: "Where do you need the service?",
    //   b1: "Provide the location for your session.",
    //   footer: "",
    // ),
    // StepModel(
    //   number: 4,
    //   title: "Package Type",
    //   description: "Choose photography package",
    //   h1: "Choose Your Package",
    //   b1: "Book now and save on our premium travel photography packages. Don't miss this opportunity to preserve your travel story with stunning photos and cinematic video.",
    //   footer: "",
    // ),
  ];

  bool get isLoggedIn => authController.isUserLoggedIn;

  int _currentPackagePage = 0; // Add this to the _RequestQuoteScreenState class
  int? get locationId => widget.locationId;
  // integrate with backend
  Future<void> _createQuote(int package) async {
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
            : '00000000';
      } else {
        email = _emailController.text;
        phoneNumber = _phoneController.text;
      }
      final startDate = _selectedDate;
      final endDate = _selectedDuration != null
          ? startDate?.add(Duration(hours: _selectedDuration!.inHours))
          : _selectedDate;
      final quote = CreateQuoteModel(
        category: 3,
        customerEmail: email,
        phoneNumber: phoneNumber,
        startDate: startDate?.toIso8601String(),
        endDate: endDate?.toIso8601String(),
        location: createBookingController.location.value,
        lat: createBookingController.myLocation.value.latitude
            .toStringAsFixed(6),
        lng: createBookingController.myLocation.value.longitude
            .toStringAsFixed(6),
        funnelPackage: package,
        description: _additionalDescriptionController.text,
        isBusiness: _usageType == 'Business' ? true : false,
      );
      Map<String, dynamic> response =
          await AddServices().createQuote(quote, isLoggedIn);
      setState(() => _isLoading = false);
      debugPrint(response.toString());
      if (response['status'] == 201) {
        _showSuccessScreen();
      } else {
        if (mounted) {
          showSnackBar(
              'Failed to send quote. Please try again.', false, context);
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      String error = parseError(e);
      if (mounted) {
        showSnackBar(error, false, context);
        currentStep = 0;
      }
    }
  }

  void _showSuccessScreen() {
    setState(() {
      _showSuccess = true;
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) GoRouter.of(context).go("/${AppRoutes.homeScreen}");
    });
  }

  List<StepModel> get visibleStepsList {
    if (isLoggedIn) {
      // Hide the first two steps for logged-in users
      return stepsList.sublist(0, 4);
    }
    return stepsList;
  }

  Widget fieldHeading(String text) => Text(
        text!,
        style: TextStyle(
          color: ColorConsts.kHeadingsAndLogosColor,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      );
  @override
  void initState() {
    // TODO: implement initState
    controller.searchController.value.text = "";
    controller.selectedCategory.value.id = null;
    controller.getAllCategories();
    createBookingController.reset();
    if (isLoggedIn) {
      setState(() {
        currentStep = 0; // Start at the first visible step for logged-in users
      });
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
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

    final steps = visibleStepsList;
    final totalSteps = steps.length;

    return Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: ColorConsts.kBackgroundColor,
        body: buildBody(context, steps, totalSteps));
  }

  Widget buildBody(
      BuildContext context, List<StepModel> steps, int totalSteps) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top bar with back and title
            // const Padding(
            //   padding: EdgeInsets.only(bottom: 12, top: 20),
            //   child: Text(
            //     "Embrace the journey, Cherish the Memories",
            //     style: TextStyle(
            //       fontSize: 22,
            //       fontWeight: FontWeight.bold,
            //     ),
            //     textAlign: TextAlign.center,
            //   ),
            // ),

            // const Text(
            //   "From iconic landmarks to hidden gems, we capture the spirit of every destination. Relive the laughter, the wonder, and the beauty of your travels through our lens. Let us turn your adventures into timeless photographs that tell your unique story.",
            //   style: TextStyle(
            //     fontSize: 12,
            //   ),
            //   textAlign: TextAlign.center,
            // ),
            // // Progress bar
            // const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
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
            const SizedBox(height: 10),
            Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text("Step ${currentStep + 1} of $totalSteps"),
                  ],
                )),
            // Progress bar
            Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0),
                child: LinearProgressIndicator(
                  value: (currentStep + 1) / totalSteps,
                  backgroundColor: ColorConsts.kCardsColor,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                      ColorConsts.kHighlightColor),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(6),
                )),
            const SizedBox(height: 18),
            // Step title and subtitle
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  steps[currentStep].title!,
                  style: const TextStyle(
                    color: ColorConsts.kHeadingsAndLogosColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                  ),
                )),
            const SizedBox(height: 4),
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  steps[currentStep].description!,
                  style: const TextStyle(
                    color: ColorConsts.kBodyTextColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                )),
            const SizedBox(height: 10),
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildStepCard(totalSteps, steps))
          ],
        ),
      ),
    );
  }

  Widget _buildStepCard(int totalSteps, List<StepModel> steps) {
    if (steps.isEmpty || currentStep < 0 || currentStep >= steps.length) {
      return const Text("No step available");
    }
    return Container(
        margin: const EdgeInsets.symmetric(
          vertical: 10,
        ),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Color(0xFF18181B),
          borderRadius: BorderRadius.circular(7),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Step title and subtitle
            // Text(
            //   steps[currentStep].h1 ?? "",
            //   textAlign: TextAlign.center,
            //   style: const TextStyle(
            //     color: ColorConsts.kHeadingsAndLogosColor,
            //     fontWeight: FontWeight.w700,
            //     fontSize: 16,
            //   ),
            // ),
            // Text(
            //   steps[currentStep].b1!,
            //   textAlign: TextAlign.center,
            //   style: const TextStyle(
            //     color: ColorConsts.kBodyTextColor,
            //     fontSize: 12,
            //     fontWeight: FontWeight.w400,
            //   ),
            // ),
            Form(
              key: _formKey,
              child: _buildStepContent(totalSteps, steps),
            ),
          ],
        ));
  }

  Widget _buildStep1(int totalSteps, List<StepModel> steps) {
    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (controller.bookingCategory.isEmpty)
              const Center(child: CircularProgressIndicator())
            else
              fieldHeading(
                'What type of photography service do you need?',
              ),
            const SizedBox(height: 8),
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
                style: TextStyle(
                    color: ColorConsts.kHeadingsAndLogosColor, fontSize: 12),
              ),
              style:
                  const TextStyle(color: ColorConsts.kTextColor, fontSize: 12),
              icon: const Icon(Icons.keyboard_arrow_down_rounded,
                  color: ColorConsts.kTextColor),
              items: List.generate(controller.bookingCategory.length, (index) {
                final cat = controller.bookingCategory[index];
                return DropdownMenuItem<int>(
                  value: index,
                  child: Text(cat!.name!),
                );
              }),
              onChanged: (val) {
                setState(() {
                  selectedCategoryIndex = val;
                  controller.selectedCategory =
                      controller.bookingCategory[val!].obs;
                });
              },
              validator: (val) => val == null ? 'Required' : null,
            ),
            if (categoryError != null)
              Text(categoryError!,
                  style: TextStyle(
                      color: ColorConsts.kCancelButtonColor, fontSize: 11)),
            const SizedBox(height: 15),
            fieldHeading(
              'Is this for business or personal use?',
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
            const SizedBox(height: 15),
            fieldHeading(
              'Additional Description (Optional)',
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _additionalDescriptionController,
              maxLines: 3,
              maxLength: 500,
              style: TextStyle(color: ColorConsts.kTextColor, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Tell us more about your photography needs...',
                hintStyle: const TextStyle(
                    color: ColorConsts.kBodyTextColor, fontSize: 12),
                filled: true,
                fillColor: ColorConsts.kCardsColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(7),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
            Text(
              'Share any specific requirements, preferences, or details about your photography needs',
              style: TextStyle(
                color: ColorConsts.kBodyTextColor,
                fontSize: 11,
              ),
            ),
            _buildNavigationButtons(totalSteps, steps),
          ],
        ));
  }

  Widget _buildDateAndTimeInput(int totalSteps, List<StepModel> steps) {
    return Container(
        height: 320,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          fieldHeading(
            'When would you like the shoot?',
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
          fieldHeading(
            'How long do you need?',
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
          _buildNavigationButtons(totalSteps, steps)
        ]));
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

  Widget _buildLocationStep(int totalSteps, [List<StepModel>? stepsOverride]) {
    return Container(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
          fieldHeading(
            'Where would you like the shoot?',
          ),
          const SizedBox(height: 6),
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
                                double.parse(lng.length > 9
                                    ? lng.substring(0, 9)
                                    : lng));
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
                          fontSize: 14,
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
          _buildNavigationButtons(totalSteps, stepsOverride!)
        ]));
  }

  Widget _buildEmailInput(int totalSteps, [List<StepModel>? stepsOverride]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldHeading(
          "Enter your Email Address",
        ),
        SizedBox(height: 8),
        inputField(
            context: context,
            title: TextFieldHint.emailFeildHint,
            controller: _emailController,
            obscureText: false,
            inputType: TextInputType.emailAddress,
            validator: Validators.validateEmail),
        if (emailError != null)
          Text(emailError!,
              style: TextStyle(
                  color: ColorConsts.kCancelButtonColor, fontSize: 11)),
        SizedBox(height: 12),
        fieldHeading(
          "Enter your Phone Number",
        ),
        SizedBox(height: 8),
        inputField(
            context: context,
            prefixText: true,
            title: TextFieldHint.phonenumberHint,
            controller: _phoneController,
            obscureText: false,
            inputType: TextInputType.number,
            validator: Validators.phoneValidation),
        if (phoneError != null)
          Text(phoneError!,
              style: TextStyle(
                  color: ColorConsts.kCancelButtonColor, fontSize: 11)),
        Padding(
          padding: const EdgeInsets.only(top: 4.0, left: 4.0),
          child: Text(
            'Enter your 8-digit phone number (e.g., 50123521).',
            style: AppStyles.h10(),
          ),
        ),
        SizedBox(height: 15),
        _buildNavigationButtons(totalSteps, stepsOverride!)
      ],
    );
  }

  void handleNext(totalSteps) {
    final steps = visibleStepsList;
    final stepNumber = steps[currentStep].number;
    if (stepNumber == 0) {
      if (controller.selectedCategory.value.id == null) {
        setState(() => categoryError = "Please select a category");
        return;
      }
      setState(() => categoryError = null);
    }

    setState(() {
      phoneError = null;
      emailError = null;
      if (currentStep < totalSteps) currentStep++;
    });

    print("Current Step: $currentStep");
  }

  handleNextOnLoggeOut() {
    final steps = visibleStepsList;
    final stepNumber = steps[currentStep].number;
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    if (!isLoggedIn && stepNumber == 4) {
      if (email.isEmpty) {
        setState(() => emailError = "Please enter your email address ");
        return;
      }
      if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) {
        setState(() => emailError = "Please enter a valid email address");
        return;
      }

      if (phone.isEmpty) {
        setState(() => phoneError = "Please enter your phone number");
        return;
      }
      if (!RegExp(r'^\d{8}$').hasMatch(phone)) {
        setState(() => phoneError =
            "Please enter a valid 8-digit Qatar phone number starting with 3, 5, 6, or 7.");
        return;
      }
    }
    _createQuote(selectedPackageId!);
  }

  Widget _buildNavigationButtons(int totalSteps,
      [List<StepModel>? stepsOverride]) {
    return Column(
      children: [
        if (stepsOverride![currentStep].type != "package")
          Padding(
            padding: const EdgeInsets.only(bottom: 16, top: 16),
            child: ElevatedButton(
              onPressed: () => currentStep == stepsList.length - 1 &&
                      !authController.isLoggedIn.value
                  ? handleNextOnLoggeOut()
                  : handleNext(totalSteps),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                backgroundColor: ColorConsts.kHeadingsAndLogosColor,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AlignmentConstants.borderRadius),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                      stepsList[currentStep].type != 'contact'
                          ? "Continue"
                          : "Get Quote",
                      style: AppStyles.buttonLarge(Colors.black)),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward),
                ],
              ),
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (currentStep > 0)
              ElevatedButton(
                onPressed: () => setState(() => currentStep--),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.black, // text color
                  backgroundColor: ColorConsts
                      .kCardsColor, // --kCardsColor or bg-gray-50 hover
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  textStyle: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w500),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6), // rounded-md
                  ),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.arrow_back,
                        color: ColorConsts.kHeadingsAndLogosColor, size: 20),
                    SizedBox(width: 8),
                    Text(
                      "Previous",
                      style:
                          TextStyle(color: ColorConsts.kHeadingsAndLogosColor),
                    ),
                  ],
                ),
              ),
            SizedBox(width: 8),
            stepsOverride![currentStep].type == "location" ||
                    stepsOverride[currentStep].type == "date"
                ? TextButton(
                    onPressed: () => setState(() => currentStep++),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey[400], // text-gray-300
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10), // px-4 py-2
                      textStyle: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w500),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6), // rounded-md
                      ),
                      backgroundColor: Colors.transparent,
                    ).copyWith(
                      overlayColor: MaterialStateProperty.resolveWith<Color?>(
                        (Set<MaterialState> states) {
                          if (states.contains(MaterialState.hovered) ||
                              states.contains(MaterialState.pressed)) {
                            return Colors.grey[700]; // hover:bg-gray-600
                          }
                          return null;
                        },
                      ),
                      foregroundColor:
                          MaterialStateProperty.resolveWith<Color?>(
                        (Set<MaterialState> states) {
                          if (states.contains(MaterialState.hovered) ||
                              states.contains(MaterialState.pressed)) {
                            return Colors.white; // hover:text-white
                          }
                          return Colors.grey[400]; // default text
                        },
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.skip_next, size: 20),
                        SizedBox(width: 8),
                        Text("Skip for now"),
                      ],
                    ),
                  )
                : SizedBox.shrink(),
          ],
        )
      ],
    );
  }

  // Step 3: Date & Duration
  Widget _buildPackageStep(int totalSteps, [List<StepModel>? stepsOverride]) {
    return Column(children: [
      SizedBox(
        height: 470,
        child: Stack(
          alignment: Alignment.center,
          children: [
            PageView.builder(
              controller: pageController,
              itemCount: travelPackages.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPackagePage = index;
                });
              },
              itemBuilder: (context, index) {
                final pkg = travelPackages[index];
                return AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  margin:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: pkg["highlighted"]
                        ? Color(0xFF232323)
                        : Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: pkg["highlighted"] ? Colors.blue : Colors.white10,
                      width: pkg["highlighted"] ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (pkg["highlighted"])
                        Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              "Most Popular",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          pkg["name"],
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: Text(
                          pkg["description"],
                          style:
                              TextStyle(fontSize: 14, color: Colors.grey[400]),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        pkg["price"],
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[400],
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(pkg["features"].length, (i) {
                        final feature = pkg["features"][i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6.0),
                          child: Row(
                            children: [
                              Icon(
                                feature["icon"],
                                size: 16,
                                color: Colors.blue[400],
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  feature["text"],
                                  style: TextStyle(fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      if (pkg["idealFor"] != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            pkg["idealFor"],
                            style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue[400],
                            ),
                          ),
                        ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.black,
                            backgroundColor: Color(0xFFFAE100), // match brand
                            minimumSize: Size(0, 48),
                            textStyle: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          onPressed: () {
                            if (authController.isLoggedIn.value) {
                              _createQuote(pkg["id"]);
                            } else {
                              selectedPackageId = pkg["id"];
                              setState(() {
                                currentStep++;
                              });
                            }
                          },
                          child: Text("Book Now"),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            // Left Arrow
            Positioned(
              left: 0,
              child: IconButton(
                icon: Icon(Icons.arrow_left,
                    size: 40,
                    color: _currentPackagePage > 0
                        ? Colors.white
                        : Colors.grey[700]),
                onPressed: _currentPackagePage > 0
                    ? () {
                        pageController.previousPage(
                            duration: Duration(milliseconds: 300),
                            curve: Curves.easeInOut);
                      }
                    : null,
              ),
            ),
            // Right Arrow
            Positioned(
              right: 0,
              child: IconButton(
                icon: Icon(Icons.arrow_right,
                    size: 40,
                    color: _currentPackagePage < travelPackages.length - 1
                        ? Colors.white
                        : Colors.grey[700]),
                onPressed: _currentPackagePage < travelPackages.length - 1
                    ? () {
                        pageController.nextPage(
                            duration: Duration(milliseconds: 300),
                            curve: Curves.easeInOut);
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
      if (!authController.isLoggedIn.value)
        _buildNavigationButtons(totalSteps, stepsOverride)
    ]);
  }

  Widget _buildStepContent(int totalSteps, [List<StepModel>? stepsOverride]) {
    final steps = stepsOverride ?? visibleStepsList;
    // Guard: if currentStep is out of range, reset to last valid step
    if (currentStep >= totalSteps) {
      setState(() {
        currentStep = totalSteps - 1;
      });
      // Show a placeholder while state updates
      return const SizedBox.shrink();
    }

    final stepIndex = currentStep;
    final stepNumber = steps[stepIndex].number;

    // For logged-in users, stepNumber will be offset (2, 3, 4, ...)
    switch (stepNumber) {
      case 0:
        // return _buildEmailInput(totalSteps, stepsOverride);
        return _buildStep1(totalSteps, stepsOverride!);
      case 1:
        return _buildDateAndTimeInput(totalSteps, stepsOverride!);
      case 2:
        return _buildLocationStep(totalSteps, stepsOverride!);
      case 3:
        return _buildPackageStep(totalSteps, stepsOverride);
      case 4:
        return _buildEmailInput(totalSteps, stepsOverride);
      default:
        return const SizedBox.shrink();
    }
  }
}

final List<Map<String, dynamic>> travelPackages = [
  {
    "id": 1,
    "name": "Snapshot",
    "price": "500 QAR",
    "description": "A clean, elegant photo session at a single destination.",
    "features": [
      {"icon": Icons.image, "text": "1 hour at one location"},
      {"icon": Icons.image, "text": "15 edited + 100 raw photos"},
      {"icon": Icons.map, "text": "Planning and posing guidance"},
    ],
    "highlighted": false,
    "icon": "pin.svg",
    "idealFor": "Perfect for quick, memorable travel documentation."
  },
  {
    "id": 2,
    "name": "Storyline",
    "price": "1,000 QAR",
    "description": "A hybrid package: photo-first, with video to add magic.",
    "features": [
      {"icon": Icons.image, "text": "2 hours at one location"},
      {"icon": Icons.image, "text": "30 edited + 200 raw photos"},
      {"icon": Icons.video_camera_front, "text": "1 short-form reel"},
      {"icon": Icons.checkroom, "text": "1–2 outfit changes"},
    ],
    "highlighted": true,
    "icon": "cinema.svg",
    "idealFor": "Great for creators, couples, and milestone trips."
  },
  {
    "id": 3,
    "name": "Odyssey",
    "price": "1,800 QAR",
    "description": "A full-blown travel film shot across iconic spots.",
    "features": [
      {"icon": Icons.image, "text": "Up to 4 hours, 2–3 locations"},
      {"icon": Icons.image, "text": "70 edited + 300 raw photos"},
      {"icon": Icons.movie, "text": "2–3 cinematic videos"},
      {"icon": Icons.explore, "text": "Story-driven editing"},
      {"icon": Icons.flight, "text": "Drone footage included"},
      {"icon": Icons.style, "text": "Route + styling support"},
    ],
    "highlighted": false,
    "icon": "crown.svg",
    "idealFor": "Ideal for proposal trips, influencers, or memory projects."
  },
];
