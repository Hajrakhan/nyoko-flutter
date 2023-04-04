import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';

//test login
Future<void> main() async {
  await dotenv.load(fileName: '.env');
  test('Login', () async {
    Auth auth = new Auth();
    final response = await Auth.login('saif', '12345678');
    //expect response to be 200
    expect(response, 200);
  });
}
