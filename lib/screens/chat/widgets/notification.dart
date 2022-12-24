import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/common.dart';

class NotificationTile extends StatefulWidget {
  final NotificationModel notification;
  const NotificationTile({super.key, required this.notification});

  @override
  State<NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends State<NotificationTile> {
  bool readMore = false;
  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: const Key('key'),
      onDismissed: (direction) => {},
      //dont slide all the way to delete
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          return false;
        }
        return true;
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: widget.notification.read == true
              ? Colors.black
              : kPrimaryColor.withOpacity(0.5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //time on left side
            Row(
              children: [
                Icon(
                  widget.notification.read == true
                      ? Icons.notifications
                      : Icons.notifications_active,
                  color: Colors.white,
                  size: 12,
                ),
                const SizedBox(
                  width: 10,
                ),
                Text(
                  timeAgo(widget.notification.created),
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: kFontFamily,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 10,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(
                  Icons.person_pin,
                  color: Colors.white,
                  size: 30,
                ),
                const SizedBox(
                  width: 10,
                ),
                readMore
                    ? Flexible(
                        fit: FlexFit.loose,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              readMore = false;
                            });
                          },
                          child: Text(
                            '${widget.notification.description}',
                            maxLines: readMore ? null : 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: kSecondaryColor,
                              fontFamily: kFontFamily,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      )
                    : Flexible(
                        fit: FlexFit.loose,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              readMore = true;
                            });
                          },
                          child: Text(
                            '${widget.notification.description}',
                            maxLines: 2,
                            style: const TextStyle(
                              color: kSecondaryColor,
                              fontFamily: kFontFamily,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
