class ValidationErrors {
  static String pleaseFillAllFields = 'Please fill all the fields';
  static String emptyDisputeField = "Please add your dispute details";
  static String completeAllSteps =
      "Please finish all required steps in the checklist to proceed";
  static String fillMandatoryFields =
      "Please ensure you fill in all mandatory details correctly and try again";
  static const String fillAllDetails = "Please fill the details";
  static String emptyOtp = 'Please enter OTP sent to your email address';

  static String emptyEmailField = 'Please enter your email address';
  static const String emptyFirstName = 'Please add your first name';
  static const String emptyLastName = 'Please add your last name';
  static const String emptyPassword = 'Please add your password';
  static const String emptyName = 'Please add your name';
  static const String emptyUsername = 'Please add your username';
  static const String emptyBio = 'Please add your bio';
  static const String emptyDetails = 'Please add your details';
  static const String emptyLink = 'Please attach a link to photos';
  static const String emptyQuestion = 'Please add your question';
  static const String emptyTitle = 'Please add a title';
  static const String emptyDescription = 'Please add a description';
  static const String emptyPrice = 'Please add a price';
  static const String incompleteFullName = 'Please add your full name';
  static const String emptyLocation = 'Please add a location';
  static const String emptyGender = 'Please add your gender';
  static const String emptyAddress = 'Please add your home address';
  static const String emptyMessage = 'Please add a message';
  static const String emptyReview = 'Please add your review';
  static const String emptyRating = "Please select a rating";
  static const String nameTooLong = 'Name is too long';
  static const String portfolioImagesCheck =
      "Please upload at least 10 photos to your portfolio and try again";
  static const String emptyPackage = 'Please select a package';
  static const String emptyCover = "Please select a cover image";
  static const String portfolioImagesGreaterthan4 =
      "Please attach at least 4 portfolio images";
  static const String emptyCategory = "Please select a category";
  static const String maxPortfolioImagesCheck =
      "You can only select up to 30 images";

  static String invalidEmail = 'Please enter a valid email address';
  static const String invalidPassword = 'Invalid password';
  static const String invalidUsername = 'Please enter a valid username';
  static String invalidEmailPassword = 'Invalid email or password';
  static String invalidOTP = 'Please enter a valid invitation code';
  static String invalidUrl = "Unable to open this link, Invalid url";

  static String invalidPrice =
      'Please enter a valid price (numbers only, with up to 2 decimal places)';
  static const String invalidPhoneNumber = 'Please enter a valid phone number';
  static const String invalidLink = 'Please attach a valid link';
  static const String invalidPDFFile = 'Please select a valid PDF file';

  static const String invalidImageType =
      "Unsupported file type. Please select a PNG or JPG image.";
  static String passwordsDoNotMatch = 'Passwords do not match';
  static String emailDoNotMatch = 'Please add same email adress in both fields';
  static String passwordmustbe8Chars = "Password must be at least 8 characters";

  static String emailAlreadyExist = 'Email already exists';
  static String usernameAlreadyExist = 'Username already exists';
  static String wrongPassword = "Incorrect password please try again";
}

class SystemErrorMessages {
  static String failedToUnblockUser = "Failed to unblock user. Try again later";
  static String emailNotFound = 'Email address not found';
  static String unknownErrorMessage = 'Unknown error please contact support';
  static String unableToSignIn = 'Invalid verification code';

  static String invalidVerificationCode =
      "Verification failed. Please enter a valid code.";

  static String reviewFailed = 'Failed to add review';
  static String bookingAlreadyConfirmed =
      'You have already confirmed a booking at this time and slot';

  static String attachLinkBeforeDelivery =
      'Please attach a link before delivering the booking';
  static String failedToUpdateStatus = 'Failed to update status';
  static String slotNotAvailable = "This Slot is not available";

  static String failedToAddFeedback =
      'We are not able to share your feedback at the moment. Please try again later';

  static String failedToUpdateCurrency =
      'We are not able to update currency at the moment. Please try again later';

  static String failedToUpdateCoverPhoto =
      "Failed to update cover photo. Try again";

  static String failedToUpdateProfilePhoto =
      "Failed to update profile photo. Try again";

  static String serverError = 'Internal Server Error';

  static String otpVerificationFailed =
      'OTP verification failed. Please try again later.';

  static String pDFUploadFailed =
      "There was an error uploading PDF file. Please try again";
  static String failedAttachLink = "Failed to attach Link. Try again later";

  static String failedToCreateDispute =
      "You can't create a dispute on this booking. Try again later";

  static String userWithActiveBookingBlocked =
      "You can't block a user with active bookings. Please resolve your bookings before blocking them";
  static String fileSizeExceedsLimit =
      "Unable to send file as the file size is greater than 16mb";
  static String activeBookingBlockError =
      "This action cannot be performed as you have an active booking. Please go to bookings for more details";
}
