import 'package:nyoko/Utils/text_consts/message_texts.dart';

class Validators {
  static String? validateEmail(String? value) {
    if (value!.isEmpty || value == '') {
      return MessageText.emptyEmailField;
    }
    // Check if the entered email is valid using a regular expression
    if (!RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$').hasMatch(value)) {
      return MessageText.invalidEmail;
    }

    return null;
  }

  static String? validateFirstName(String? value) {
    if (value!.isEmpty || value == '') {
      return 'Please add your first name.';
    }
    return null;
  }

  static String? validateLastName(String? value) {
    if (value!.isEmpty) {
      return 'Please add your last name';
    }
    return null;
  }

  static String? passwordValidation(String? value) {
    if (value!.isEmpty || value == '') {
      return 'Please add your password';
    }
    if (value!.length < 8) {
      return 'Invalid password!';
    }
    return null;
  }

  static String? fullNameValidation(String? value) {
    // Remove leading and trailing spaces and print the value
    String trimmedValue = value!.trim();
    print(trimmedValue.replaceAll(" ", ""));

    // Check if the input is empty
    if (trimmedValue.isEmpty) {
      return 'Please add your name';
    }

    // Check if the input has exactly two words
    if (trimmedValue.split(' ').length != 2) {
      return 'Please add your full name';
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
      return 'Please add your question';
    }
    return null;
  }

  static String? titleValidation(value) {
    if (value.isEmpty) {
      return 'Please add a title';
    }
    return null;
  }

  static String? descriptionValidation(value) {
    if (value.isEmpty) {
      return 'Please add a description';
    }
    return null;
  }

  static String? priceValidation(value) {
    if (value.isEmpty) {
      return 'Please add a price';
    }
    return null;
  }

  static String? locationValidation(value) {
    if (value.isEmpty) {
      return 'Please add a Location';
    }
    return null;
  }

  static String? genderValidation(value) {
    if (value.isEmpty) {
      return 'Please add your gender';
    }
    return null;
  }

  static String? addressValidation(value) {
    if (value.isEmpty) {
      return 'Please add your home address';
    }
    return null;
  }

  static String? dobValidation(value) {
    // if (value.isEmpty) {
    //   return 'Please add your date of Birth';
    // }
    return null;
  }

  static String? phoneValidation(value) {
    // if (value.isEmpty) {
    //   return 'Please add your phone number';
    // }
    return null;
  }

  static String? languageValidation(value) {
    // if (value.isEmpty) {
    //   return 'Please add your languages';
    // }
    return null;
  }

  static String? bioValidation(value) {
    if (value.isEmpty) {
      return 'Please add your bio';
    }
    return null;
  }

  static String? cameraValidation(value) {
    // if (value.isEmpty) {
    //   return 'Please Add your camera';
    // }
    return null;
  }

  static String? detailValidation(value) {
    if (value.isEmpty) {
      return 'Please add your details';
    }
    return null;
  }

  static String? attachALinkValidation(value) {
    if (value.isEmpty) {
      return 'Please attach a link to photos';
    } else if (!Uri.parse(value).isAbsolute) {
      return 'Please attach a valid link';
    }

    return null;
  }

  static String? messageValidation(value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please add a message';
    }
    return null;
  }

  static String? reviewValidation(value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please add your review';
    }
    return null;
  }
}
