import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/text_consts/text_field_hints.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/homescreen/widgets/package_slider_web.dart';
import 'package:nyoko/models/quote.dart';
import 'package:nyoko/models/stepModel.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:localstorage/localstorage.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class BooknowScreen extends StatefulWidget {
  final int? locationId;
  const BooknowScreen({super.key, this.locationId});

  @override
  State<BooknowScreen> createState() => _RequestQuoteScreenState();
}

class _RequestQuoteScreenState extends State<BooknowScreen> {
  final HomeController controller = Get.put(HomeController());
  PageController pageController = PageController();

  final AuthController authController = Get.find<AuthController>();
  CreateBookingController createBookingController =
      Get.put(CreateBookingController());
  final _formKey = GlobalKey<FormState>();

  int currentStep = 0;
  int? selectedCategoryIndex;
  DateTime? _selectedDate;
  Duration? _selectedDuration;
  String _email = '';
  String _phone = '';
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

  List<StepModel> stepsList = [
    StepModel(
      number: 0,
      title: "Mobile Number ",
      description: "Enter your contact number",
      h1: "What's your mobile number?",
      b1: "We'll use this to contact you about your photography session",
      footer:
          "We respect your privacy. Your number will only be used for service updates.",
    ),
    StepModel(
      number: 1,
      title: "Email Address",
      description: "Enter your email address",
      h1: "What's your email address?",
      b1: "We'll use this to send you updates about your request",
      footer:
          "We respect your privacy. Your email will only be used for request updates",
    ),
    StepModel(
      number: 2,
      title: "Package Type",
      description: "Choose photography package",
      h1: "Choose Your Package",
      b1: "Book now and save on our premium travel photography packages. Don't miss this opportunity to preserve your travel story with stunning photos and cinematic video.",
      footer: "",
    )
  ];
  bool get isLoggedIn => authController.isUserLoggedIn;

  int _currentPackagePage = 0; // Add this to the _RequestQuoteScreenState class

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
            : '+9744444444';
      } else {
        email = _emailController.text;
        phoneNumber = _phoneController.text;
      }
      final startDate = _selectedDate;
      final endDate =
          startDate?.add(Duration(hours: _selectedDuration!.inHours));
      final quote = CreateQuoteModel(
        category:
            controller.categories.firstWhere((cat) => cat.name == 'Travel').id,
        customerEmail: email,
        phoneNumber: phoneNumber,
        startDate: startDate?.toIso8601String(),
        endDate: endDate?.toIso8601String(),
        location: createBookingController.location.value,
        lat: createBookingController.myLocation.value.latitude.toString(),
        lng: createBookingController.myLocation.value.longitude.toString(),
        funnelPackage: package,
        mapLocation: locationId,
      );
      Map<String, dynamic> response =
          await Bookings().createQuote(quote, isLoggedIn);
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
      if (mounted) GoRouter.of(context).go("/${AppRoutes.homeScreen}");
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    if (isLoggedIn) {
      setState(() {
        currentStep = 2;
      });
    }
    super.initState();
  }

  @override
  void initState() {
    // TODO: implement initState
    if (isLoggedIn) {
      setState(() {
        currentStep = 2;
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

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorConsts.kBackgroundColor,
      body: SafeArea(
          child: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Top bar with back and title
              Padding(
                padding: EdgeInsets.only(bottom: 12, top: 20),
                child: Text(
                  "Embrace the journey, Cherish the Memories",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              Text(
                "From iconic landmarks to hidden gems, we capture the spirit of every destination. Relive the laughter, the wonder, and the beauty of your travels through our lens. Let us turn your adventures into timeless photographs that tell your unique story.",
                style: TextStyle(
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
              // Progress bar
              if (!isLoggedIn)
                Padding(
                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: stepsList.map((e) {
                        final isCompleted = e.number! < currentStep;
                        final isCurrent = e.number == currentStep;
                        return Column(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? Colors.green
                                    : (isCurrent
                                        ? Colors.grey.shade200
                                        : Colors.grey.shade800),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  if (!isCompleted)
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 4,
                                    )
                                ],
                              ),
                              child: Center(
                                child: isCompleted
                                    ? Icon(Icons.check,
                                        color: Colors.white, size: 20)
                                    : Text(
                                        "${e.number! + 1}",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isCurrent
                                              ? Colors.black
                                              : Colors.grey.shade400,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Step Label
                            Column(children: [
                              Text(
                                e.title!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isCurrent
                                      ? Colors.grey.shade200
                                      : Colors.grey.shade400,
                                ),
                              ),
                            ])
                          ],
                        );
                      }).toList(),
                    )),
              if (!isLoggedIn)
                Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: LinearProgressIndicator(
                      value: (currentStep + 1) / stepsList.length,
                      backgroundColor: ColorConsts.kCardsColor,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          ColorConsts.kHighlightColor),
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(6),
                    )),

              //   // Step content
              if (!isLoggedIn)
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text("Step ${currentStep + 1} of ${stepsList.length}"),
                  ],
                ),
              const SizedBox(height: 12),
              _buildStepCard(stepsList.length, stepsList)
            ],
          ),
        ),
      )),
    );
  }

  Widget _buildStepCard(int totalSteps, List<StepModel> steps) {
    if (steps.isEmpty || currentStep < 0 || currentStep >= steps.length) {
      return const Text("No step available");
    }
    return Container(
        margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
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
          children: [
            // Step title and subtitle
            Text(
              steps[currentStep].h1 ?? "",
              style: const TextStyle(
                color: ColorConsts.kHeadingsAndLogosColor,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              steps[currentStep].b1!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ColorConsts.kBodyTextColor,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: _buildStepContent(totalSteps),
            ),
          ],
        ));
  }

  Widget _buildPhoneInput(totalSteps) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Phone Number",
            style: TextStyle(
                color: Colors.grey[200], fontWeight: FontWeight.bold)),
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
        _buildNavigationButtons(totalSteps),
      ],
    );
  }

  Widget _buildEmailInput(totalStep) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Email Address",
            style: TextStyle(
                color: Colors.grey[200], fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        inputField(
            context: context,
            title: TextFieldHint.emailFeildHint,
            controller: _emailController,
            obscureText: false,
            inputType: TextInputType.emailAddress,
            validator: Validators.validateEmail),
        _buildNavigationButtons(totalStep)
      ],
    );
  }

  void handleNext(totalSteps) {
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();

    if (currentStep == 0) {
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

    if (currentStep == 2) {
      if (email.isNotEmpty && !RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) {
        setState(() => emailError = "Please enter a valid email address");
        return;
      }
    } else {
      setState(() {
        phoneError = null;
        emailError = null;
        if (currentStep < totalSteps) currentStep++;
      });
    }

    print("Current Step: $currentStep");
  }

  Widget _buildNavigationButtons(totalStep) {
    return Row(
      children: [
        if (currentStep > 0)
          Expanded(
            child: OutlinedButton(
              onPressed: () => setState(() => currentStep--),
              child: Text("Previous"),
            ),
          ),
        SizedBox(width: 8),
        if (currentStep < 2)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16, top: 16),
              child: ElevatedButton(
                onPressed: () => handleNext(totalStep),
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
                    Text("Continue",
                        style: AppStyles.buttonLarge(Colors.black)),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  // Step 3: Date & Duration
  Widget _buildStep3(int totalSteps) {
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
                            _createQuote(pkg["id"]);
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
      if (!authController.isLoggedIn.value) _buildNavigationButtons(totalSteps)
    ]);
  }

  Widget _buildStepContent(int totalSteps) {
    // Guard: if currentStep is out of range, reset to last valid step
    if (currentStep >= totalSteps) {
      setState(() {
        currentStep = totalSteps - 1;
      });
      // Show a placeholder while state updates
      return const SizedBox.shrink();
    }

    switch (currentStep) {
      case 0:
        return _buildPhoneInput(totalSteps);
      case 1:
        return _buildEmailInput(totalSteps);
      case 2:
        return _buildStep3(totalSteps);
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
