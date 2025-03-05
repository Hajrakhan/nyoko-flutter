import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_uxcam/flutter_uxcam.dart';
import 'package:gal/gal.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class MessagingController extends GetxController {
  static const _pageSize = 10;
  Rx<LatLng> myLocation = const LatLng(25.271252, 51.527233).obs;
  RxString location = "".obs;
  TextEditingController searchController = TextEditingController();

  ChatController chatController = ChatController();
  List<ChatModel> chats = [];
  List<ChatModel> paginatedChats = [];
  int? unreadMessageLength;
  RxList<Message> messages1 = <Message>[].obs;
  Rx<PagingController<int, MessageModel>> messagesPagingController =
      Rx(PagingController(firstPageKey: 0, invisibleItemsThreshold: 5));
  RxInt currentChatId = 0.obs;
  RxBool messagesIsLoading = true.obs;
  RxString connectionStatus = 'Connecting'.obs;
  GoogleMapController? mapController;

  final ScrollController scrollController = ScrollController();
  @override
  void onInit() {
    super.onInit();
  }

  Future<void> connectToChat(int id) async {
    try {
      final chat = await chatController.connectToChat(id);

      chat.stream
          .where((event) => event != 'messages_past')
          .listen((event) async {
        var newMessage = json.decode(event);
        connectionStatus.value = "";
        if (newMessage['message'] != null) {
          final messageNew = MessageModel.fromJson(newMessage['message']);

          addMessage(messageNew);
        }
      });
    } catch (e) {
      FlutterUxcam.logEvent('Error connecting to chat $e');
    }
  }

  void initMessagesPagingController() {
    messagesPagingController.value =
        PagingController(firstPageKey: 0, invisibleItemsThreshold: 5);
  }

  void addMessage(MessageModel message) {
    // Check if the message ID is not already present in _messages list
    bool isMessagePresent = messagesPagingController.value.itemList!
        .any((msg) => msg.id == message.id);
    if (!isMessagePresent) {
      messagesPagingController.value.itemList?.insert(0, message);
    }
    messagesPagingController.value.notifyListeners();
  }

  Future<void> seen(int id) async {
    ChatControllerGetx chatControllerGetx = Get.find();

    try {
      await chatController.markChatAsRead(id);
      await chatControllerGetx.getUnreadMessagesCount();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendMessage(MessageModel message) async {
    try {
      MessageModel messageSent =
          await chatController.sendMessage(message.toMap());
      int chatId = messageSent.chatId!;
      if (chats.indexWhere((element) => element.chat!.id == chatId) == -1) {}
      addMessage(messageSent);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendLocation(MessageModel message) async {
    try {
      MessageModel messageSent =
          await chatController.sendMessage(message.toMap());
      int chatId = messageSent.chatId!;
      if (chats.indexWhere((element) => element.chat!.id == chatId) == -1) {}
      addMessage(messageSent);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> getPaginatedMessages(int pageKey, int chatId) async {
    try {
      final skip = pageKey * _pageSize;

      List<MessageModel> newMessages =
          await chatController.getPaginatedMessages(
        chatId,
        _pageSize,
        skip,
      );

      if (newMessages.isEmpty && pageKey == 0) {
        // No messages at all
        messagesPagingController.value.appendLastPage([]);
      } else if (newMessages.isEmpty) {
        // No more messages, but we had some before
        messagesPagingController.value.appendLastPage([]);
      } else {
        final nextPageKey = pageKey + 1;
        messagesPagingController.value.appendPage(newMessages, nextPageKey);
      }
    } catch (e) {
      messagesPagingController.value.error = e;
    }
  }

  sendImage(
    List<XFile> images,
    chatId,
    context,
  ) async {
    for (int i = 0; i < images.length; i++) {
      try {
        Uint8List bytes = await images[i].readAsBytes();
        MessageModel messageSent1;

        if (kIsWeb) {
          messageSent1 =
              await chatController.sendFileByWeb(bytes, chatId, false);
        } else {
          messageSent1 = await chatController.sendFile(images[i].path, chatId);
        }
        messageSent1.chatId = chatId;
        if (chats.indexWhere((element) => element.chat!.id == chatId) == -1) {}
        // addMessage(messageSent1);
      } catch (e) {
        rethrow;
      }
    }
    EasyLoading.dismiss();
  }

  sendFile(
    FilePickerResult file,
    chatId,
    context,
  ) async {
    try {
      MessageModel messageSent1;
      if (kIsWeb) {
        messageSent1 = await chatController.sendFileByWeb(
            file.files.first.bytes!, chatId, true);
      } else {
        messageSent1 =
            await chatController.sendFile(file!.paths.first!, chatId);
      }
      messageSent1.chatId = chatId;
      if (chats.indexWhere((element) => element.chat!.id == chatId) == -1) {}
    } catch (e) {
      rethrow;
    }
    EasyLoading.dismiss();
  }

  downloadOneImage(String url) async {
    notify(
        filePath: '',
        text1: 'Downloading',
        progress: 1,
        text2: '',
        sound: false);
    await downloadAndSaveToGallery(url);
    notify(
        filePath: jsonEncode(
          {"uri": 'photos-redirect://', "type": "gallery"},
        ),
        text1: 'Downloaded',
        progress: 100,
        text2: 'Download successful',
        sound: true);
  }

  Future<void> disconnectFromChat() async {
    try {
      await chatController.disconnectFromChat();
      print('disconnectFromChat');

      clearMessages();
    } catch (e) {
      rethrow;
    }
  }

  void clearMessages() {
    messagesPagingController.value.itemList?.clear();
    messagesPagingController.value.refresh();
    if (messagesPagingController.value.itemList != null) {
      messagesPagingController.value.dispose();
    }
  }

  @override
  void dispose() {
    connectionStatus.value = "disposing";
    super.dispose();
    connectionStatus.value = "Connecting";

    chatController.disconnectFromChat();
  }

  Future<void> downloadAndSaveToGallery(String url) async {
    var response = await Dio()
        .get(url, options: Options(responseType: ResponseType.bytes));

    try {
      Uint8List imageData = Uint8List.fromList(response.data);
      var result = await Gal.putImageBytes(imageData);
    } catch (e) {
      print(e);
    }
  }

  downloadOnePDF(String dropboxFile) async {
    notify(
        filePath: '',
        text1: 'Downloading',
        progress: 1,
        text2: '',
        sound: false);
    var dio = Dio();
    String filePath;
    var fileName = "${DateTime.now().toString()}.pdf";
    if (Platform.isIOS) {
      var dir = await getApplicationDocumentsDirectory();
      filePath = '${dir.path}/$fileName';
    } else {
      var dir = await getExternalStorageDirectory();
      filePath = '${dir!.path}/$fileName';
    }
    if (await Permission.storage.request().isGranted) {
      try {
        await dio.download(dropboxFile, filePath,
            onReceiveProgress: (rec, total) {});
      } catch (e) {
        print(e);
      }
    } else {
      print('Permission not granted');
    }
    notify(
        filePath: "",
        text1: 'Downloaded',
        progress: 100,
        text2: 'Download successful',
        sound: true);
  }

  notify({
    String? text1,
    String? text2,
    int? progress,
    bool? sound,
    required String filePath,
  }) {
    final notificationPush = FlutterLocalNotificationsPlugin();

    return notificationPush.show(
        0,
        text1,
        text2,
        NotificationDetails(
          iOS: DarwinNotificationDetails(
            presentSound: sound!,
          ),
          android: AndroidNotificationDetails(
            'channel id',
            'channel NAME',
            priority: Priority.low,
            playSound: false,
            importance: Importance.low,
            ongoing: true,
            //show progress bar
            showProgress: true,
            progress: progress!,
          ),
        ),
        payload: filePath);
  }
}
