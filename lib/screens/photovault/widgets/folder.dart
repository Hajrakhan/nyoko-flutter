import 'package:flutter/material.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:provider/provider.dart';

class FolderWidget extends StatefulWidget {
  final DeliverableModel deliverable;
  final bool isPhotographer;
  const FolderWidget(
      {super.key, required this.deliverable, required this.isPhotographer});

  @override
  State<FolderWidget> createState() => _FolderWidgetState();
}

class _FolderWidgetState extends State<FolderWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        children: [
          Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                color: Colors.grey,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.folder,
                color: Colors.white,
                size: 50,
              )),
          const SizedBox(
            height: 10,
          ),
          Consumer<UserP>(
            builder: (context, UserP user, child) {
              return FutureBuilder(
                  future: widget.isPhotographer
                      ? user
                          .getUserData(widget.deliverable.booking.user.id ?? 0)
                      : user.getUserData(
                          widget.deliverable.booking.photographer.id ?? 0),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.done) {
                      return Text(
                        '${snapshot.data?.username}',
                        style: Theme.of(context).textTheme.bodyLarge,
                      );
                    }
                    return const Text('Loading...');
                  });
            },
          ),
        ],
      ),
    );
  }
}
