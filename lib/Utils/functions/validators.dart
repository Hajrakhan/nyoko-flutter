import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';

class Validators {
  static String? validateEmail(String? value) {
    if (value!.isEmpty || value == '') {
      return ValidationErrors.emptyEmailField;
    }
    // Check if the entered email is valid using a regular expression
    if (!RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$').hasMatch(value)) {
      return ValidationErrors.invalidEmail;
    }

    return null;
  }

  static String? validateFirstName(String? value) {
    if (value!.isEmpty || value == '') {
      return ValidationErrors.emptyFirstName;
    }
    return null;
  }

  static String? validateLastName(String? value) {
    if (value!.isEmpty) {
      return ValidationErrors.emptyLastName;
    }
    return null;
  }

  static String? passwordValidation(String? value) {
    if (value!.isEmpty || value == '') {
      return ValidationErrors.emptyPassword;
    }
    if (value.length < 8) {
      return ValidationErrors.invalidPassword;
    }
    return null;
  }

  static String? fullNameValidation(String? value) {
    // Remove leading and trailing spaces and print the value
    String trimmedValue = value!.trim();
    // Check if the input is empty
    if (trimmedValue.isEmpty) {
      return ValidationErrors.emptyName;
    }
    //30 char limit
    if (trimmedValue.length > 40) {
      return ValidationErrors.nameTooLong;
    }
    // Check if the input has at least two words
    // if (trimmedValue.split(' ').length < 2) {
    //   return ValidationErrors.incompleteFullName;
    // }

    return null;
  }

  static String? questionValidation(value) {
    if (value.trim().isEmpty) {
      return ValidationErrors.emptyQuestion;
    }
    return null;
  }

  static String? titleValidation(value) {
    if (value.trim().isEmpty) {
      return ValidationErrors.emptyTitle;
    }
    return null;
  }

  static String? descriptionValidation(value) {
    if (value.trim().isEmpty) {
      return ValidationErrors.emptyDescription;
    }
    return null;
  }

  static String? priceValidation(String? value) {
    if (value == null || value.isEmpty) {
      return ValidationErrors.emptyPrice;
    }
    final priceRegex = RegExp(r'^[0-9]+(\.[0-9]{1,2})?$');
    if (!priceRegex.hasMatch(value)) {
      return ValidationErrors.invalidPrice;
    }
    return null;
  }

  static String? locationValidation(value) {
    if (value.isEmpty) {
      return ValidationErrors.emptyLocation;
    }
    return null;
  }

  static String? genderValidation(value) {
    if (value.isEmpty) {
      return ValidationErrors.emptyGender;
    }
    return null;
  }

  static String? addressValidation(String value) {
    if (value.trim().isEmpty) {
      return ValidationErrors.emptyAddress;
    }
    return null;
  }

  static String? dobValidation(value) {
    // if (value.isEmpty) {
    //   return 'Please add your date of Birth';
    // }
    return null;
  }

  static String? phoneValidation(String? value) {
    if (value == null || value.trim().isEmpty) {
      return ValidationErrors.emptyPhoneField;
    }

    final trimmedValue = value.trim();

    // Check if it's a valid number and contains only digits
    final isNumeric = RegExp(r'^\d+$').hasMatch(trimmedValue);

    if (!isNumeric) {
      return ValidationErrors.invalidPhoneNumber;
    }

    // Length check (adjust range based on your requirement)
    if (trimmedValue.length < 9 || trimmedValue.length > 15) {
      return ValidationErrors.invalidPhoneNumber;
    }

    return null;
  }

  static String? languageValidation(value) => null;

  static String? bioValidation(value) {
    if (value.trim().isEmpty) {
      return ValidationErrors.emptyBio;
    }
    return null;
  }

  static String? cameraValidation(value) => null;

  static String? detailValidation(value) {
    if (value.isEmpty) {
      return ValidationErrors.emptyDetails;
    }
    return null;
  }

  static String? disputeValidation(value) {
    if (value.isEmpty) {
      return ValidationErrors.emptyDisputeField;
    }
    return null;
  }

  static String? attachALinkValidation(value) {
    if (value.isEmpty) {
      return ValidationErrors.emptyLink;
    } else if (!Uri.parse(value).isAbsolute) {
      return ValidationErrors.invalidLink;
    }

    return null;
  }

  static String? messageValidation(value) {
    if (value == null || value.trim().isEmpty) {
      return ValidationErrors.emptyMessage;
    }
    return null;
  }

  static String? reviewValidation(value) {
    if (value == null || value.trim().isEmpty) {
      return ValidationErrors.emptyReview;
    }
    return null;
  }
}
