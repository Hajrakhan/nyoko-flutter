import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class Validators {
  static String? validateEmail(String? value) {
    print(value);
    if (value!.isEmpty || value == '') {
      return 'Please enter your email';
    }
    // Check if the entered email is valid using a regular expression
    if (!RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$').hasMatch(value)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  static String? validateFirstName(String? value) {
    if (value!.isEmpty || value == '') {
      return 'Please enter your first name';
    }
    return null;
  }

  static String? validateLastName(String? value) {
    if (value!.isEmpty) {
      return 'Please enter your Last name';
    }
    return null;
  }

  static String? passwordValidation(String? value) {
    if (value!.isEmpty || value == '') {
      return 'Please enter your password';
    }
    if (value!.length < 8) {
      return 'Invalid password!';
    }
    return null;
  }

  static String? fullNameValidation(String? value) {
    if (value!.isEmpty || value == '') {
      return 'Please enter your name';
    }
    if (value.split(' ').length < 2) {
      return 'Please enter your full name';
    }
    return null;
  }

  static String? usernameValidation(String? value) {
    value = value!.trim();
    RegExp usernameRegex = RegExp(r'^[a-zA-Z0-9_\,.]{8,20}$');
    if (!usernameRegex.hasMatch(value!)) {
      return 'Invalid username';
    }
    return null;
  }

  static String? questionValidation(value) {
    if (value.isEmpty) {
      return 'Please enter your question';
    }
    return null;
  }

  static String? titleValidation(value) {
    if (value.isEmpty) {
      return 'Please enter a title';
    }
    return null;
  }

  static String? descriptionValidation(value) {
    if (value.isEmpty) {
      return 'Please enter a description';
    }
    return null;
  }

  static String? priceValidation(value) {
    if (value.isEmpty) {
      return 'Please enter a price';
    }
    return null;
  }

  static String? locationValidation(value) {
    if (value.isEmpty) {
      return 'Please enter a Location';
    }
    return null;
  }

  static String? genderValidation(value) {
    if (value.isEmpty) {
      return 'Please Add your gender';
    }
    return null;
  }

  static String? addressValidation(value) {
    if (value.isEmpty) {
      return 'Please Add your home address';
    }
    return null;
  }

  static String? dobValidation(value) {
    if (value.isEmpty) {
      return 'Please Enter your date of Birth';
    }
    return null;
  }

  static String? phoneValidation(value) {
    if (value.isEmpty) {
      return 'Please Add your phone number';
    }
    return null;
  }

  static String? languageValidation(value) {
    if (value.isEmpty) {
      return 'Please Add your languages';
    }
    return null;
  }

  static String? bioValidation(value) {
    if (value.isEmpty) {
      return 'Please Add your bio';
    }
    return null;
  }

  static String? cameraValidation(value) {
    if (value.isEmpty) {
      return 'Please Add your camera';
    }
    return null;
  }

  static String? detailValidation(value) {
    if (value.isEmpty) {
      return 'Please enter your details';
    }
    return null;
  }

  static String? messageValidation(value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a message';
    }
    return null;
  }

  static String? reviewValidation(value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your review';
    }
    return null;
  }
}
