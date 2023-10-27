import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/common.dart';
import 'package:badges/badges.dart' as badges;
import 'package:nyoko/screens/chat/chats.dart';
import 'package:nyoko/screens/photoshoots.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

class NotificationTile extends StatefulWidget {
  final NotificationModel notification;
  const NotificationTile({super.key, required this.notification});

  @override
  State<NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends State<NotificationTile> {
  bool readMore = false;
  List bookingScreenType = [
    'booking_request_sent',
    'new_booking_request',
    'booking_accepted_by_photographer',
    'booking_cancelled_by_photographer',
    'booking_completed',
    'booking_expired',
    'approval_request_approved'
  ];
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        setState(() {
          widget.notification.read = true;
        });
        //if widget.notification.type == 'new_chat' go to chat screen or typ is included in bookingScreenType go to booking screen
        if (widget.notification.type == 'new_chat') {
          PersistentNavBarNavigator.pushNewScreen(context,
              screen: NotificationsScreen(), withNavBar: true);
        }
        if (bookingScreenType.contains(widget.notification.type)) {
          PersistentNavBarNavigator.pushNewScreen(context,
              screen: const PhotoshootScreen(), withNavBar: true);
        } else {
          PersistentNavBarNavigator.pushNewScreen(context,
              screen: NotificationsScreen(), withNavBar: true);
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: widget.notification.read == true
              ? Colors.black
              : ColorConsts.kCardsColor,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: widget.notification.read == true
                    ? Colors.white
                    : Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: widget.notification.read == false
                    ? const Icon(
                        Icons.notifications,
                        size: 15,
                        color: Colors.white,
                      )
                    : const Icon(
                        Icons.notifications,
                        size: 15,
                        color: Colors.black,
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  badges.Badge(
                    showBadge: widget.notification.read == false,
                    child: Text(
                      '${widget.notification.title}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.notification.description ?? '',
                    maxLines: readMore ? 10 : 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        timeAgo(widget.notification.created),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      //   GestureDetector(
                      //     onTap: () {
                      //       setState(() {
                      //         readMore = !readMore;
                      //       });
                      //     },
                      //     child: Text(
                      //       readMore ? 'Read less' : 'Read more',
                      //       style: const TextStyle(
                      //         color:Colors.white,
                      //         fontSize: 12,
                      //       ),
                      //     ),
                      //   ),
                      // ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
