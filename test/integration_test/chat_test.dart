import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:web_socket_channel/io.dart';

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  group("Chat for user", () {
    setUp(() async {
      await Auth.logout();
      await Auth.login('integration_user@nyoko.com', 'Test@Pass1');
    });
    test("Get Chats", () async {
      final chats = await ChatController.getChats(0, 10);
      expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
    });

    test("Create Chat", () async {
      final chat = await ChatController().createChat(76, 266);
      expect(chat, isA<ChatModel>(), reason: "Valid Chat");
    });

    test("Connect to a chat", () async {
      IOWebSocketChannel chat = await ChatController().connectToChat(257);
      expect(chat, isA<IOWebSocketChannel>(), reason: "Valid Chat");
    });
    //mark chat as read
    test("Mark Chat as Read", () async {
      await ChatController().markChatAsRead(257);
    });

    test("Send Message", () async {
      final message = Message(
        chatId: 257,
        message: "Test Message",
        seenByUser: true,
      );
      final response = await ChatController().sendMessage(message);
      expect(response, isA<Message>(), reason: "Valid Message");
    });
  });
}
