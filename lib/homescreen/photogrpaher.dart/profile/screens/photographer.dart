import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer_app.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer_web.dart';

class PhotographerScreen extends StatefulWidget {
  final int id;
  int chatId;
  int? bookingId;
  PhotographerScreen(
      {Key? key, required this.chatId, required this.id, this.bookingId})
      : super(key: key);

  @override
  State<PhotographerScreen> createState() => _PhotographerScreenState();
}

class _PhotographerScreenState extends State<PhotographerScreen> {
  PhotographerController photographerController =
      Get.put(PhotographerController());
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        photographerController.getPhotographerProfileById(widget.id);
      }
    });

    super.initState();
  }

  @override
  void didChangeDependencies() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        photographerController.getPhotographerProfileById(widget.id);
      }
    });
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return PhotographerScreenWeb(
          id: widget.id,
          chatId: widget.chatId,
          bookingId: widget.bookingId,
        );
      } else {
        return PhotographerScreenApp(
          id: widget.id,
          bookingId: widget.bookingId,
          chatId: widget.chatId,
        );
      }
    });
  }
}
