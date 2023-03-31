import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:nyoko/backend/auth.dart';

//test login
void main() {
  test('Login', () async {
    Auth auth = new Auth();
    final response = await Auth.login('saif', '12345678');
    expect(response, 200);
  });
}
