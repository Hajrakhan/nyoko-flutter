import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/backend/locations.dart';
import 'package:nyoko/models/chat.dart';
import 'package:nyoko/models/invite.dart';
import 'package:nyoko/models/location.dart';
import 'package:nyoko/models/searched.dart';
import 'package:nyoko/screens/common/contact_us.dart';
import 'package:web_socket_channel/io.dart';

void main() {
  setUp(() async {
    await dotenv.load(fileName: '.env');
    const email = 'hajra@nyoko.com';
    const password = 'Qwerty@123';
    final responseLogin = await Auth.login(email, password);
    expect(responseLogin, 200);
  });
  group('Chat APIs', () {
    var chatId;
    test('verify get chats', () async {
      final response = await ChatController.getChats();
      chatId = response.first.chat!.id;
      // ignore: unnecessary_type_check
      expect(response.every((element) => element is ChatModel), true);
    });

    test('verify create chat', () async {
      final response = await ChatController().createChat(81, 76);
      // ignore: unnecessary_type_check
      expect(response, isA<ChatModel>());
    });

    test('verify send message', () async {
      final message = Message(
          message: 'testChat',
          chatId: chatId,
          seen: false,
          seenByUser: false,
          userId: ErId(id: 76));
      final sendMessageResponse = await ChatController().sendMessage(message);

      // ignore: unnecessary_type_check
      expect(sendMessageResponse, isA<Message>());
    });

    test('verify connect to chat', () async {
      // final response = await ChatController().createChat(76, 81);

      final response = await ChatController().connectToChat(chatId);

      // ignore: unnecessary_type_check
      expect(response, isA<IOWebSocketChannel>());
    });

    test('verify disconnect to chat', () async {
      // final response = await ChatController().createChat(76, 81);

      final response = await ChatController().connectToChat(chatId);

      // ignore: unnecessary_type_check
      expect(response, isA<IOWebSocketChannel>());
    });
  });
}
