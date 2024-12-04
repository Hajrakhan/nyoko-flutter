import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/packages/notifications/screens/messages/Widgets/chat_loading.dart';
import 'package:nyoko/packages/notifications/screens/messages/messaging-app.dart';
import 'package:nyoko/packages/notifications/screens/messages/messaging-controller.dart';
import 'package:nyoko/packages/notifications/widgets/booking_tile.dart';
import 'package:nyoko/packages/notifications/widgets/image_tile.dart';
import 'package:nyoko/packages/notifications/widgets/map_tile.dart';
import 'package:nyoko/packages/notifications/widgets/message.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

Widget showMessages(int chatId, MessagingController messagingController,
    String name, bool isWeb, ScrollController scrollController) {
  return PagedListView<int, Message>(
    scrollController: scrollController,
    pagingController: messagingController.messagesPagingController.value,
    reverse: true,
    restorationId: "messages",
    builderDelegate: PagedChildBuilderDelegate<Message>(
      //loading initial
      firstPageProgressIndicatorBuilder: (context) => Scaffold(
        body: Center(child: shimmerMessages(isWeb)),
      ),
      noItemsFoundIndicatorBuilder: (context) => Center(child: Container()),
      itemBuilder: (context, message, index) {
        if (message.type == "text") {
          return MessageTile(
            isRead: message.seen ?? false,
            time: timeAgo(message.created),
            profileImageUrl: '${message.userId!.profilePhoto}',
            message: message.message ?? '',
            isMe: ProfileController()
                .isMe(null, username: message.userId?.username),
          );
        } else if (messageTypeBookings.contains(message.type)) {
          return BookingTile(
            price: AuthController().isVerifiedPhotographer
                ? message.bookingModel!.photographerCurrencyPrice!.toString()
                : message.bookingModel!.userCurrencyPrice!.toString(),
            index: index,
            messageId: message.id,
            type: message.type!,
            name: name,
            chatId: message.chatId!,
            isWeb: isWeb,
            isMe: ProfileController()
                .isMe(null, username: message.userId?.username),
            booking: message.bookingModel,
            bookingId: int.parse(message.message!),
          );
        } else if (messageImageTypes.contains(message.type)) {
          return ImageTile(
            index: index,
            messageId: message.id,
            type: "Photo",
            name: name,
            chatId: message.chatId!,
            isMe: ProfileController()
                .isMe(null, username: message.userId?.username),
          );
        } else if (messageDocTypes.contains(message.type)) {
          return ImageTile(
            index: index,
            messageId: message.id,
            type: "File",
            name: name,
            chatId: message.chatId!,
            isMe: ProfileController()
                .isMe(null, username: message.userId?.username),
          );
        } else if (message.type == "pdf") {
          return ImageTile(
            index: index,
            messageId: message.id,
            type: "pdf",
            name: name,
            chatId: message.chatId!,
            isMe: ProfileController()
                .isMe(null, username: message.userId?.username),
          );
        } else {
          return MapTile(
            isWeb: isWeb,
            cameraPosition: CameraPosition(
              target: message.latlng!,
              zoom: 16,
            ),
            latLng: message.latlng!,
            index: index,
            isMe: ProfileController()
                .isMe(null, username: message.userId?.username),
          );
        }
      },
    ),
  );
}
