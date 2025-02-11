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
    super.initState();
    adminControlller = Get.put(AdminControlller()); // Initialize once
    adminControlller.getApprovalRequest();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    adminControlller.getApprovalRequest();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return AdminApprovalRequestScreenWeb();
      } else {
        return AdminApprovalRequestScreenApp();
      }
    });
  }
}
