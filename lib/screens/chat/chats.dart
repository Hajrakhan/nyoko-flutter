import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/notification_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/screens/chat/messaging.dart';
import 'package:nyoko/screens/chat/widgets/chattile.dart';
import 'package:nyoko/screens/chat/widgets/dropDown.dart';
import 'package:nyoko/screens/chat/widgets/notification.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class NotificationsScreen extends StatelessWidget {
  static const routeName = '/notifications';
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    Provider.of<NotificationProvider>(context, listen: false)
        .getNotifications();
    Provider.of<ChatProvider>(context, listen: false).getChats();
    bool isLogedIn = Provider.of<Authentication>(context).isAuth;
    return Scaffold(
        appBar: AppBar(
          backgroundColor: kBackgroundColor,
          elevation: 0,
          title: TopBar(
            title: 'NYOKO',
            logedIn: false,
          ),
        ),
        body: ContainedTabBarView(
          tabs: const [
            Tab(
              text: 'Messages',
            ),
            Tab(
              text: 'Notifications',
            ),
            Tab(
              text: 'New',
            ),
          ],
          onChange: (index) {
            if (index == 0) {
              Provider.of<ChatProvider>(context, listen: false).getChats();
            }
          },
          tabBarProperties: TabBarProperties(
              height: 50,
              margin: const EdgeInsets.only(
                  bottom: 30, top: 20, left: 20, right: 20),
              background: Container(
                decoration: const BoxDecoration(
                  color: kInputFieldColor,
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
              ),
              indicatorColor: kSecondaryColor,
              labelColor: kSecondaryColor,
              unselectedLabelColor: kTextColor,
              labelStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              )),
          views: [
            //a simple message screen
            Container(
              alignment: Alignment.centerLeft,
              child: Consumer<ChatProvider>(
                builder: (context, ChatProvider chat, child) {
                  return ListView.builder(
                    itemCount: chat.chats.length,
                    itemBuilder: (context, index) {
                      return chatTile(
                        image: isPhotographer
                            ? '${chat.chats[index].chat.userId.profilePhoto}'
                            : '${chat.chats[index].chat.photographerId.profilePhoto}',
                        title: isPhotographer
                            ? '${chat.chats[index].chat.userId.firstName} ${chat.chats[index].chat.userId.lastName}'
                            : '${chat.chats[index].chat.photographerId.firstName} ${chat.chats[index].chat.photographerId.lastName}',
                        time: timeAgo(chat.chats[index].lastMessage.created),
                        subtitle: chat.chats[index].lastMessage.message,
                        isSeen:
                            chat.chats[index].lastMessage.userId?.username ==
                                        chat.chats[index].chat.photographerId
                                            .username &&
                                    isPhotographer
                                ? chat.chats[index].lastMessage.seen
                                : true,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MessagingScreen(
                                chatId: chat.chats[index].chat.id,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),

            Expanded(
              child: Consumer<NotificationProvider>(
                builder: (context, NotificationProvider notification, child) {
                  return Column(
                    children: [
                      //mark all as read icon
                      Container(
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                            Provider.of<NotificationProvider>(context,
                                    listen: false)
                                .markAllAsRead();
                          },
                          child: Row(
                            children: const [
                              Text(
                                'Mark all as read',
                                style: TextStyle(
                                  color: kTextColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Icon(
                                Icons.check_circle,
                                color: kSecondaryColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      //notification list
                      Consumer<NotificationProvider>(
                        builder: (context, NotificationProvider notification,
                            child) {
                          return Expanded(
                            flex: 1,
                            child: ListView.builder(
                              itemCount: notification.notifications.length,
                              itemBuilder: (context, index) {
                                return NotificationTile(
                                    notification:
                                        notification.notifications[index]);
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
            //announcements
            Container(
              padding: const EdgeInsets.only(left: 20, top: 20),
              alignment: Alignment.centerLeft,
              child: const Text(
                'Announcements',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: isPhotographer
            ? const AuthBottomBar(currentIndex: 3)
            : const BottomBar(
                currentIndex: 3,
              ));
  }
}
