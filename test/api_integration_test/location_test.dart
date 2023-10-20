import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/locations.dart';
import 'package:nyoko/models/invite.dart';
import 'package:nyoko/models/location.dart';
import 'package:nyoko/models/searched.dart';
import 'package:nyoko/screens/common/contact_us.dart';

void main() {
  setUp(() async {
    await dotenv.load(fileName: '.env');
    const email = 'hajra@nyoko.com';
    const password = 'Qwerty@123';
    final responseLogin = await Auth.login(email, password);
    expect(responseLogin, 200);
  });
  group('Location APIs', () {
    test('verify add location', () async {
      final model = LocationsModel(
          id: null,
          name: "Qatar",
          googlePlaceId: "ChIJ_5rmWOZAXz4Rds1cCBnjBWM",
          googleId: '',
          locality: "Dubai - United Arab Emirates",
          areaLevel1: "Qatar",
          areaLevel2: "Dubai - United Arab Emirates",
          country: "Dubai - United Arab Emirates",
          address: "Qatar - Dubai - United Arab Emirates",
          featured: false);
      final response = await LocationData().addLocation(model);

      // ignore: unnecessary_type_check
      expect(response, isA<LocationsModel>());
    });
  });
}
