import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/backend/portfolio.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/backend/transactions.dart';
import 'package:nyoko/models/currency.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/models/dropboxFile.dart';
import 'package:nyoko/models/file.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/portfolio.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/models/searched.dart';
import 'package:nyoko/models/searchedUser.dart';
import 'package:nyoko/models/topten.dart';
import 'package:nyoko/models/transection.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/models/updatepassword.dart';
import 'package:nyoko/models/user.dart';
import 'package:web_socket_channel/io.dart';

void main() {
  const userId = 81, bookingId = 'Qwerty@123';
  setUp(() async {
    await dotenv.load(fileName: '.env');
    const email = 'hajra@nyoko.com';
    const password = 'Qwerty@123';
    final responseLogin = await Auth.login(email, password);
    expect(responseLogin, 200);
  });
  group('Transaction APIs', () {
    test('getTopTen() should return a TopTenModel', () async {
      final result = await TransactionsBe.getTopTen();

      // Ensure the result is a TopTenModel
      expect(result, isA<TopTenModel>());
    });

    test('payments() should return a List of Transaction', () async {
      final results = await TransactionsBe.payments();

      // Ensure the results are a list of Transaction
      expect(results, isA<List<Transaction>>());
    });
  });
}
