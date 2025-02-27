import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/admin/admin-controlller.dart';
import 'package:nyoko/admin/screens/pending-photographer-profile/phootgrapher-profile-app.dart';
import 'package:nyoko/admin/screens/pending-photographer-profile/photographer-profile-web.dart';

class PendingPhotographerProfileAdmin extends StatefulWidget {
  PendingPhotographerProfileAdmin({super.key, required this.id});
  int id;

  @override
  State<PendingPhotographerProfileAdmin> createState() =>
      _PhotographerProfileAdminState();
}

class _PhotographerProfileAdminState
    extends State<PendingPhotographerProfileAdmin> {
  @override
  void initState() {
    AdminControlller adminController = Get.put(AdminControlller());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        adminController.getPhotographerProfileById(widget.id);
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return PhotographerProfileAdminWeb(
          id: widget.id,
        );
      } else {
        return PhotographerProfileAdminApp(
          id: widget.id,
        );
      }
    });
  }
}
