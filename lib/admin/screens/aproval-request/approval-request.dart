import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/admin/admin-controlller.dart';
import 'package:nyoko/admin/screens/aproval-request/aproval-request-app.dart';
import 'package:nyoko/admin/screens/aproval-request/aproval-request-web.dart';

class AdminApprovalRequestScreen extends StatefulWidget {
  AdminApprovalRequestScreen({super.key});

  @override
  State<AdminApprovalRequestScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<AdminApprovalRequestScreen> {
  late AdminControlller adminControlller;

  @override
  void initState() {
    adminControlller = Get.put(AdminControlller());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        adminControlller.getApprovalRequest();
      }
    });
    super.initState();
  }

  @override
  void didChangeDependencies() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        adminControlller.getApprovalRequest();
      }
    });
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return AdminApprovalRequestScreenWeb();
      } else {
        return AdminApprovalRequestScreenApp(
          screenName: approvalRequestScreen,
        );
      }
    });
  }
}
