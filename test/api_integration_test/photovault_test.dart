import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/models/dropboxFile.dart';
import 'package:nyoko/models/notification.dart';
import 'package:web_socket_channel/io.dart';

void main() {
  var bookingId = 77;
  setUp(() async {
    await dotenv.load(fileName: '.env');
    const email = 'adam@nyoko.com';
    const password = 'Pass@Pass2';
    final responseLogin = await Auth.login(email, password);
    expect(responseLogin, 200);
  });
  group('Photovault APIs', () {
    test('verify get folders', () async {
      final response = await PhotovaultBackend().getFolders();

      // ignore: unnecessary_type_check
      expect(response.every((element) => element is DeliverableModel), true);
    });

    test('verify make delivery folder', () async {
      final response = await PhotovaultBackend().makeDeliveryFolder(bookingId);
      // ignore: unnecessary_type_check
      expect(response, 200);
    });

    test('verify get picture', () async {
      final response = await PhotovaultBackend().getPictures(bookingId);

      // ignore: unnecessary_type_check
      expect(response.every((element) => element is DropboxFileModel), true);
    });

    test('verify upload pictures to dropbox', () async {
      final response = await PhotovaultBackend().uploadFileToDropbox(79,
          "/Users/apple/Documents/FlutterDev/projects/nyoko-flutter-main/nyoko-flutter/assets/sample.jpeg");

      // ignore: unnecessary_type_check
      expect(response, 200);
    });

    test('downloadFilesUrl should return string', () async {
      // final response = await ChatController().createChat(76, 81);

      final response = await PhotovaultBackend().downloadFilesUrl(bookingId);

      // ignore: unnecessary_type_check
      expect(response, isA<String>());
    });
  });
}
