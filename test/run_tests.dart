import 'dart:io';

void main() {
  
  List<String> testFiles = [
    //User side test cases
    'test/integration_test/User/signup_test.dart',
    //auth.dart file has a test case to be uncommented
    'test/integration_test/User/auth_test.dart',
    'test/integration_test/User/forgot_password_test.dart',
    'test/integration_test/User/common_settings_test.dart',
    // 'test/integration_test/User/becomeaphotographer_test.dart',
    'test/integration_test/User/profile_test.dart',
    'test/integration_test/User/account_test.dart',

    //Photographer side test cases 
    // 'test/integration_test/Photographer/approval_test.dart',
    'test/integration_test/Photographer/packages_test.dart',
    'test/integration_test/Photographer/chat_test.dart',
    'test/integration_test/Photographer/transaction_test.dart',
    'test/integration_test/Photographer/bookings_test.dart',
    'test/integration_test/Photographer/rating_review_revenue_test.dart',
    // 'test/integration_test/Photographer/disable_delete_test.dart'

  ];

  for (var testFile in testFiles) {
    print('Running $testFile...');
    final result = Process.runSync('flutter', ['test', testFile]);

    // Check if the test passed
    if (result.exitCode != 0) {
      print('Test failed: $testFile');
      print(result.stdout);
      print(result.stderr);
      exit(1); // Exit with an error code
    } else {
      print('Test passed: $testFile');
    }
  }
}
