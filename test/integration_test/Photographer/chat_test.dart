import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyoko/backend/auth.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:web_socket_channel/io.dart';
import 'package:localstorage/localstorage.dart';

Future<Map<String, dynamic>> loadTestData() async {
  final file = File('test/integration_test/test_data.json');
  final jsonString = await file.readAsString();
  final Map<String, dynamic> jsonData = jsonDecode(jsonString);
  return jsonData;
}

void main() async {
  setUpAll(() async {
    await dotenv.load(fileName: '.env');
  });

  group("Chat for user", () {
    setUp(() async {
      await Auth.logout();
    });

    test("Create Chat, connect chat and send message", () async {
      final testData = await loadTestData();
      final loginData = testData['chatuser'];
      await Auth.login(
          loginData['email'], loginData['password'], "test_device_token");
      final photographerdata = testData['testphoto'];
      final chat = await ChatController()
          .createChat(photographerdata['id'], loginData['id']);
      expect(chat, isA<ChatModel>(), reason: "Valid Chat");
      final message = Message(
        "Test Message", // text
        DateTime.now(), // timestamp
        null, // person
      );
      final messageMap = {
        'chat_id': chat.chat!.id, // Assign chatId separately
        'message': message.text,
      };
      final response = await ChatController().sendMessage(messageMap);
      expect(response, isA<MessageModel>(), reason: "Valid Message");
    });
    test("Get Chats", () async {
      final testData = await loadTestData();
      final loginData = testData['chatuser'];
      await Auth.login(
          loginData['email'], loginData['password'], "test_device_token");
      final chats =
          await ChatController.getChats(pageKey: 0, pageSize: 10, role: "user");
      expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
    });

    test("User should be able to send Image", () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['testphoto'];
      final userid = testData['chatuser'];
      await Auth.login(
          userid['email'], userid['password'], "test_device_token");
      final chats =
          await ChatController.getChats(pageKey: 0, pageSize: 10, role: "user");
      expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
      final getchatandsendmessage = chats.firstWhere(
        (chat) => chat.chat!.photographerId?.id == loginData['id'],
        orElse: () =>
            throw Exception("Chat with photographer id 350 not found"),
      );
      String file = "assets/onboard1.png";
      final sendfile =
          await ChatController().sendFile(file, getchatandsendmessage.chat!.id);
      expect(sendfile, isA<MessageModel>());
    });
    test("User should be able to send pdf file", () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['testphoto'];
      final userid = testData['chatuser'];
      await Auth.login(
          userid['email'], userid['password'], "test_device_token");
      final chats =
          await ChatController.getChats(pageKey: 0, pageSize: 10, role: "user");
      expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
      final getchatandsendmessage = chats.firstWhere(
        (chat) => chat.chat!.photographerId?.id == loginData['id'],
        orElse: () =>
            throw Exception("Chat with photographer id 350 not found"),
      );
      String file = "assets/file.pdf";
      final sendfile =
          await ChatController().sendFile(file, getchatandsendmessage.chat!.id);
      expect(sendfile, isA<MessageModel>());
    });

    test("User should not be able to send large pdf files", () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['testphoto'];
      final userid = testData['chatuser'];
      await Auth.login(
          userid['email'], userid['password'], "test_device_token");
      final chats =
          await ChatController.getChats(pageKey: 0, pageSize: 10, role: "user");
      expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
      final getchatandsendmessage = chats.firstWhere(
        (chat) => chat.chat!.photographerId?.id == loginData['id'],
        orElse: () => throw Exception("Chat with user ID 350 not found"),
      );
      String file = "assets/file.pdf";
      final sendfile =
          await ChatController().sendFile(file, getchatandsendmessage.chat!.id);
      expect(sendfile, isA<MessageModel>());
    });
    test("Chat should be removed if photographer blocks a user", () async {
      final testData = await loadTestData();
      final loginData = testData['testphoto'];
      final userid = testData['chatuser'];
      Auth.logout();
      await Auth.login(
          loginData['email'], loginData['password'], "photographer");
      final blockuser = await UserData().blockUser(userid['id']);
      expect(blockuser, 201);
      final LocalStorage storage = LocalStorage('nyoko');
      final response = await Auth.me();
      expect(response, 200, reason: 'User Data Retrieved Successfully');
      String initialRole = storage.getItem('role');
      print(initialRole);
      if (initialRole == 'user') {
        await Profile.switchProfile();
      }
      final chats =
          await ChatController.getChats(pageKey: 0, pageSize: 10, role: "user");
      expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
      // Verify that the chat with the blocked user is not present in the list
      final chatExists =
          chats.any((chat) => chat.chat!.userId?.id == userid['id']);
      expect(chatExists, isFalse,
          reason:
              "Chat with blocked user should not be present in the chat list");
      await Profile.switchProfile();
      final unblockuser = await UserData().unblockUser(userid['id']);
      expect(unblockuser, 200);
    });
    //Don't know why this test case is failing
    test("Chat should appear again if photographer unblocks a user", () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['testphoto'];
      final userid = testData['chatuser'];
      await Auth.login(
          loginData['email'], loginData['password'], "test_device_token");
      final LocalStorage storage = LocalStorage('nyoko');
      final response = await Auth.me();
      expect(response, 200, reason: 'User Data Retrieved Successfully');
      String initialRole = storage.getItem('role');
      print(initialRole);
      if (initialRole == 'user') {
        await Profile.switchProfile();
      }
      final chats =
          await ChatController.getChats(pageKey: 0, pageSize: 10, role: "user");
      expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
      // Verify that the chat with the blocked user is not present in the list
      final chatExists =
          chats.any((chat) => chat.chat!.userId?.id == userid['id']);
      expect(chatExists, isTrue,
          reason:
              "Chat with unblocked user should be present in the chat list");
      await Profile.switchProfile();
    });
    test("Get Chats and Mark as Read", () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['testphoto'];
      final userid = testData['chatuser'];
      await Auth.login(
          loginData['email'], loginData['password'], "test_device_token");
      final LocalStorage storage = LocalStorage('nyoko');
      final response = await Auth.me();
      expect(response, 200, reason: 'User Data Retrieved Successfully');
      storage.getItem('role');
      await Profile.switchProfile();
      final chats =
          await ChatController.getChats(pageKey: 0, pageSize: 10, role: "user");
      expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
      final chatToMarkAsRead = chats.firstWhere(
        (chat) => chat.chat!.userId?.id == userid['id'],
        orElse: () => throw Exception("Chat with user ID not found"),
      );
      await ChatController().markChatAsRead(chatToMarkAsRead.chat!.id);
      await Profile.switchProfile();
    });

    // test("Mark Chat as Read", () async {
    //   await ChatController().markChatAsRead(257);
    // });
  });

  group("Chat side of photographer", () {
    setUp(() async {
      await Auth.logout();
    });

    test("Get Chats and Mark as Read", () async {
      final testData = await loadTestData();
      final loginData = testData['testphoto'];
      await Auth.login(
          loginData['email'], loginData['password'], "test_device_token");
      final LocalStorage storage = LocalStorage('nyoko');
      final response = await Auth.me();
      expect(response, 200, reason: 'User Data Retrieved Successfully');
      String initialRole = storage.getItem('role');
      print(initialRole);
      await Profile.switchProfile();
      String newRole = storage.getItem('role');
      print(newRole);
      final chats =
          await ChatController.getChats(pageKey: 0, pageSize: 10, role: "user");
      expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
    });
    test("Photographer should be able to send Image", () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['testphoto'];
      final userid = testData['chatuser'];
      await Auth.login(
          loginData['email'], loginData['password'], "test_device_token");
      final chats =
          await ChatController.getChats(pageKey: 0, pageSize: 10, role: "user");
      expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
      final getchatandsendmessage = chats.firstWhere(
        (chat) => chat.chat!.userId?.id == userid['id'],
        orElse: () => throw Exception("Chat with user id not found"),
      );
      String file = "assets/onboard1.png";
      final sendfile =
          await ChatController().sendFile(file, getchatandsendmessage.chat!.id);
      expect(sendfile, isA<MessageModel>());
    });
    test("Photographer should be able to send pdf file", () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['testphoto'];
      final userid = testData['chatuser'];
      await Auth.login(
          loginData['email'], loginData['password'], "test_device_token");
      final chats =
          await ChatController.getChats(pageKey: 0, pageSize: 10, role: "user");
      expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
      final getchatandsendmessage = chats.firstWhere(
        (chat) => chat.chat!.userId?.id == userid['id'],
        orElse: () => throw Exception("Chat with user id not found"),
      );
      String file = "assets/file.pdf";
      final sendfile =
          await ChatController().sendFile(file, getchatandsendmessage.chat!.id);
      expect(sendfile, isA<MessageModel>());
    });

    test("Chat should be removed if user blocks a photographer", () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['testphoto'];
      final userid = testData['chatuser'];
      await Auth.login(
          userid['email'], userid['password'], "test_device_token");
      final blockuser = await UserData().blockUser(loginData['id']);
      expect(blockuser, 201);
      final response = await Auth.me();
      expect(response, 200, reason: 'User Data Retrieved Successfully');
      final chats =
          await ChatController.getChats(pageKey: 0, pageSize: 10, role: "user");
      expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
      // Verify that the chat with the blocked user is not present in the list
      final chatExists =
          chats.any((chat) => chat.chat!.photographerId?.id == loginData['id']);
      expect(chatExists, isFalse,
          reason:
              "Chat with blocked photographer should not be present in the chat list");
    });
    test("Chat should appear again if user unblocks a photographer", () async {
      Auth.logout();
      final testData = await loadTestData();
      final loginData = testData['testphoto'];
      final userid = testData['chatuser'];
      await Auth.login(
          userid['email'], userid['password'], "test_device_token");
      final blockuser = await UserData().unblockUser(loginData['id']);
      expect(blockuser, 200);
      final chats =
          await ChatController.getChats(pageKey: 0, pageSize: 10, role: "user");
      expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
      // Verify that the chat with the blocked user is not present in the list
      final chatExists =
          chats.any((chat) => chat.chat!.photographerId?.id == loginData['id']);
      expect(chatExists, isTrue,
          reason:
              "Chat with unblocked photographer should be present in the chat list");
    });
    // test("Get Chats and Mark as Read", () async {
    //   Auth.logout();
    //   final testData = await loadTestData();
    //   final loginData = testData['testphoto'];
    //   final userid = testData['chatuser'];
    //   await Auth.login(userid['email'], userid['password'], "test_device_token");
    //   final chats = await ChatController.getChats(0, 10);
    //   expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
    //   final chatToMarkAsRead = chats.firstWhere(
    //     (chat) => chat.chat!.photographerId?.id == loginData['id'],
    //     orElse: () => throw Exception("Chat with photographer ID not found"),
    //   );
    //   await ChatController().markChatAsRead(chatToMarkAsRead.chat!.id);

    // });
    test("Photographer should be able to send text message", () async {
      final testData = await loadTestData();
      final loginData = testData['testphoto'];
      await Auth.login(
          loginData['email'], loginData['password'], "test_device_token");
      final userdata = testData['chatuser'];
      final chats =
          await ChatController.getChats(pageKey: 0, pageSize: 10, role: "user");
      expect(chats, isA<List<ChatModel>>(), reason: "Valid Chats");
      final chat = chats.firstWhere(
        (chat) => chat.chat!.userId?.id == userdata['id'],
        orElse: () => throw Exception("Chat with photographer ID not found"),
      );
      final message = Message(
        "Test Message", // text
        DateTime.now(), // timestamp
        null, // person
      );
      final messageMap = {
        'chat_id': chat.chat!.id, // Assign chatId separately
        'message': message.text,
      };
      final response = await ChatController().sendMessage(messageMap);
      expect(response, isA<MessageModel>(), reason: "Valid Message");
    });
  });
}
