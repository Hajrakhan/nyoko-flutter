import 'package:badges/badges.dart' as badges;
import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/Utils/consts/tab_bar_properties.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/providers/announcementp.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/notification_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/chat/messaging.dart';
import 'package:nyoko/screens/chat/widgets/annoumcement_card.dart';
import 'package:nyoko/screens/chat/widgets/chattile.dart';
import 'package:nyoko/screens/notification.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shimmer/shimmer.dart';

class NotificationsScreen extends StatelessWidget {
  static const routeName = 'notifications';
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tabWidth = [
      MediaQuery.of(context).size.width * 0.28,
      MediaQuery.of(context).size.width * 0.39,
      MediaQuery.of(context).size.width * 0.21,
    ];
    final RefreshController chatRefreshController =
        RefreshController(initialRefresh: true);
    final RefreshController notificationRefreshController =
        RefreshController(initialRefresh: true);

    final RefreshController announcementRefreshController =
        RefreshController(initialRefresh: true);

    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();

    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(
            top: AlignmentConstants.topPadding,
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TopBar(title: 'Inbox'),
            Expanded(
              flex: 9,
              child: ContainedTabBarView(
                tabs: [
                  Consumer<ChatProvider>(
                    builder: (context, ChatProvider notif, child) {
                      int unreadMessages = 0;
                      if (notif.chats().isNotEmpty) {
                        print('chat lenth on UI folder');
                        if (isPhotographer) {
                          unreadMessages = notif
                              .chats()
                              .map((e) => e.message?.seen == false &&
                                      e.message?.userId!.id !=
                                          e.chat?.photographerId!.id
                                  ? 1
                                  : 0)
                              .reduce((value, element) => value + element);
                        } else {
                          unreadMessages = notif
                              .chats()
                              .map((e) => e.message?.seen == false &&
                                      e.message?.userId!.id !=
                                          e.chat?.userId!.id
                                  ? 1
                                  : 0)
                              .reduce((value, element) => value + element);
                        }
                      }
                      return SizedBox(
                        width: tabWidth[0],
                        child: getTab(
                          'Messages',
                          notif.chats().isNotEmpty ? unreadMessages > 0 : false,
                          '$unreadMessages',
                        ),
                      );
                    },
                  ),
                  Consumer<NotificationProvider>(
                    builder: (context, NotificationProvider notif, child) {
                      return SizedBox(
                        width: tabWidth[1],
                        child: getTab(
                          'Notifications',
                          notif.notifications.isNotEmpty
                              ? notif.notifications
                                      .map((e) => e.read == false ? 1 : 0)
                                      .reduce(
                                          (value, element) => value + element) >
                                  0
                              : false,
                          '${notif.notifications.isNotEmpty ? notif.notifications.map((e) => e.read == false ? 1 : 0).reduce((value, element) => value + element) : 0}',
                        ),
                      );
                    },
                  ),
                  SizedBox(
                    width: tabWidth[2],
                    child: const Tab(
                      text: 'New',
                    ),
                  ),
                ],
                onChange: (index) {
                  if (index == 0) {
                    Provider.of<ChatProvider>(context, listen: false)
                        .getChats();
                  }
                },
                tabBarProperties: tabBarProperties,
                views: [
                  //a simple message screen
                  Container(
                    alignment: Alignment.topCenter,
                    child: Consumer<ChatProvider>(
                      // ignore: curly_braces_in_flow_control_structures
                      builder: (context, ChatProvider chat, child) {
                        if (chat.chatIsLoading) {
                          return Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: ListView.builder(
                              itemCount: 5,
                              padding: EdgeInsets.zero,
                              itemBuilder: (context, index) {
                                return Container(
                                  margin: const EdgeInsets.symmetric(
                                      vertical:
                                          AlignmentConstants.spaceBetweenCards),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: ColorConsts.kInputFieldColor,
                                    borderRadius: BorderRadius.circular(
                                        AlignmentConstants.borderRadius),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color: ColorConsts
                                              .kHeadingsAndLogosColor,
                                          borderRadius: BorderRadius.circular(
                                              AlignmentConstants.borderRadius),
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 10,
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              width: double.infinity,
                                              height: 10,
                                              color: ColorConsts
                                                  .kHeadingsAndLogosColor,
                                            ),
                                            const SizedBox(
                                              height: 10,
                                            ),
                                            Container(
                                              width: double.infinity,
                                              height: 10,
                                              color: ColorConsts
                                                  .kHeadingsAndLogosColor,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          );
                        }

                        if (chat.chats().isEmpty) {
                          return nothingFound('No Messages yet');
                        }
                        if (chat.chats().isNotEmpty) {
                          return SmartRefresher(
                            controller: chatRefreshController,
                            onRefresh: () async {
                              await Provider.of<ChatProvider>(context,
                                      listen: false)
                                  .getChats();
                              chatRefreshController.refreshCompleted();
                            },
                            child: ListView.builder(
                              itemCount: chat.chats().length,
                              padding: EdgeInsets.zero,
                              itemBuilder: (context, index) {
                                return chatTile(
                                  image: isPhotographer
                                      ? '${chat.chats()[index].chat?.userId?.profilePhoto}'
                                      : '${chat.chats()[index].chat?.photographerId?.profilePhoto}',
                                  title: isPhotographer
                                      ? '${chat.chats()[index].chat?.userId?.firstName} ${chat.chats()[index].chat?.userId?.lastName}'
                                      : '${chat.chats()[index].chat?.photographerId?.firstName} ${chat.chats()[index].chat?.photographerId?.lastName}',
                                  time: timeAgo(
                                      chat.chats()[index].message?.created),
                                  subtitle:
                                      chat.chats()[index].message?.message ??
                                          '',
                                  isSeen: isPhotographer
                                      ? (chat.chats()[index].message?.seen ==
                                                  false &&
                                              chat
                                                      .chats()[index]
                                                      .message
                                                      ?.userId!
                                                      .id !=
                                                  chat
                                                      .chats()[index]
                                                      .chat
                                                      ?.photographerId!
                                                      .id)
                                          ? false
                                          : true
                                      : (chat.chats()[index].message?.seen ==
                                                  false &&
                                              chat
                                                      .chats()[index]
                                                      .message
                                                      ?.userId!
                                                      .id !=
                                                  chat
                                                      .chats()[index]
                                                      .chat
                                                      ?.userId!
                                                      .id)
                                          ? false
                                          : true,
                                  onTap: () {
                                    PersistentNavBarNavigator.pushNewScreen(
                                      context,
                                      screen: MessagingScreen(
                                        chatId: chat.chats()[index].chat!.id,
                                        id: isPhotographer
                                            ? chat
                                                .chats()[index]
                                                .chat!
                                                .userId!
                                                .id
                                            : chat
                                                .chats()[index]
                                                .chat!
                                                .photographerId!
                                                .id,
                                        name: isPhotographer
                                            ? '${chat.chats()[index].chat!.userId!.firstName} ${chat.chats()[index].chat!.userId!.lastName}'
                                            : '${chat.chats()[index].chat!.photographerId!.firstName} ${chat.chats()[index].chat!.photographerId!.lastName}',
                                        avatar: isPhotographer
                                            ? '${chat.chats()[index].chat!.userId!.profilePhoto}'
                                            : '${chat.chats()[index].chat!.photographerId!.profilePhoto}',
                                      ),
                                      withNavBar: false,
                                    );
                                  },
                                );
                              },
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  //notification
                  Container(
                    alignment: Alignment.topCenter,
                    child: Consumer<NotificationProvider>(
                      builder:
                          (context, NotificationProvider notification, child) {
                        return SmartRefresher(
                          controller: notificationRefreshController,
                          onRefresh: () async {
                            await Provider.of<NotificationProvider>(context,
                                    listen: false)
                                .getNotifications();
                            notificationRefreshController.refreshCompleted();
                          },
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  getButton(() {
                                    Provider.of<NotificationProvider>(context,
                                            listen: false)
                                        .markAllAsRead();
                                  }, 'Read all', ColorConsts.kAcceptButtonColor,
                                      Icons.check_circle),

                                  getButton(() {
                                    Provider.of<NotificationProvider>(context,
                                            listen: false)
                                        .deleteNotifications();
                                  },
                                      'Delete all',
                                      ColorConsts.kCancelButtonColor,
                                      Icons.delete),
                                  //delete all icon same as mark all as read
                                ],
                              ),
                              if (notification.notifications.isNotEmpty)
                                Expanded(
                                  flex: 1,
                                  child: ListView.builder(
                                    padding: EdgeInsets.zero,
                                    itemCount:
                                        notification.notifications.length,
                                    itemBuilder: (context, index) {
                                      return NotificationTile(
                                        notification:
                                            notification.notifications[index],
                                        notificationRefreshController:
                                            notificationRefreshController,
                                      );
                                    },
                                  ),
                                ),
                              if (notification.notifications.isEmpty)
                                nothingFound(
                                  'You don\'t have any new notifications yet, but when you do, you\'ll see them here.',
                                )
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  //announcements
                  Container(
                    alignment: Alignment.topCenter,
                    child: ChangeNotifierProvider(
                      create: (context) => AnoouncementP(),
                      child: Consumer<AnoouncementP>(
                        builder: (context, AnoouncementP announcement, chisld) {
                          if (announcement.isEmpty) {
                            return nothingFound(
                              'You don\'t have any new announcements yet, but when you do, you\'ll see them here.',
                            );
                          }
                          if (announcement.loading) {
                            return const Center(
                                child: SpinKitCircle(
                              color: ColorConsts.kHeadingsAndLogosColor,
                            ));
                          }
                          return SmartRefresher(
                            controller: announcementRefreshController,
                            onRefresh: () async {
                              await Provider.of<AnoouncementP>(context,
                                      listen: false)
                                  .fetchAnnouncements(limit: 10, offset: 0);

                              announcementRefreshController.refreshCompleted();
                            },
                            child: ListView.builder(
                              itemCount: announcement.announcements.length,
                              itemBuilder: (context, index) {
                                return announcementCard(
                                    time: timeAgo(announcement
                                        .announcements[index].created),
                                    date:
                                        '${announcement.announcements[index].created!.day}/${announcement.announcements[index].created!.month}/${announcement.announcements[index].created!.year}',
                                    title:
                                        '${announcement.announcements[index].title}',
                                    description:
                                        '${announcement.announcements[index].description}',
                                    id:
                                        '${announcement.announcements[index].id}',
                                    image:
                                        '${announcement.announcements[index].featuredImage}',
                                    url: announcement.announcements[index].url,
                                    location: 'Doha, Qatar',
                                    category: 'Announcement',
                                    context: context);
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget getTab(title, bool showBadge, String text) => Tab(
        child: badges.Badge(
          position: badges.BadgePosition.topEnd(
              top: text.length > 1 ? -11 : -13,
              end: text.length > 1 ? -18 : -16),
          showBadge: showBadge,
          badgeContent: Text(
            text,
            style: TextStyle(
                color: ColorConsts.kCancelButtonColor,
                fontWeight: FontWeight.w500,
                fontSize: (text.length > 1) ? 10 : 12),
          ),
          badgeStyle: badges.BadgeStyle(
            padding: EdgeInsets.all(text.length > 1 ? 4 : 5),
            badgeColor: ColorConsts.kCancelButtonColor
                .withOpacity(0.2), // Adjust the opacity as needed
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(
                color: ColorConsts.kCancelButtonColor, width: 1),
          ),
          child: Text(title),
        ),
      );

  Widget nothingFound(String message) => Container(
        padding: const EdgeInsets.only(
          top: 20,
        ),
        child: Container(
          // padding: EdgeInsets.symmetric(horizontal: 22),
          width: double.infinity,
          height: 200,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: ColorConsts.kCardsColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                message,
                style: const TextStyle(
                  color: ColorConsts.kBodyTextColor,
                  fontFamily: kFontFamily,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 10,
              ),
            ],
          ),
        ),
      );

  Widget getButton(onTap, String? text, Color color, IconData icon) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        margin: const EdgeInsets.only(top: 10),
        alignment: Alignment.centerRight,
        //glass effect
        decoration: BoxDecoration(
          color: ColorConsts.kBackgroundColor,
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.2),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: onTap,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 20,
                  // color: const Color.fromARGB(255, 56, 2, 2),
                  color: color),
              const SizedBox(
                width: 5,
              ),
              Text(
                text!,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
}
