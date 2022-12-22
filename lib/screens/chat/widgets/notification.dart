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
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //time on left side
            Row(
              children: [
                const Icon(
                  Icons.access_time,
                  color: Colors.white,
                  size: 12,
                ),
                const SizedBox(
                  width: 10,
                ),
                Text(
                  timeAgo(widget.notification.created),
                  style: TextStyle(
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
