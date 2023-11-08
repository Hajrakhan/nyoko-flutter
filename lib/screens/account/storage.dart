import 'package:flutter/material.dart';
import 'package:nyoko/screens/account/widgets/storage_connect_button.dart';
import 'package:nyoko/screens/account/widgets/storage_connected.dart';

class StorageScreen extends StatefulWidget {
  static const routeName = 'storage';
  const StorageScreen({super.key});

  @override
  State<StorageScreen> createState() => _StorageScreenState();
}

class _StorageScreenState extends State<StorageScreen> {
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Storage'),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
          child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            storageConnectButton(context),
            storageConected(context, 'Dropbox', 'app.nyoko@gmail.com')
          ],
        ),
      )),
    );
  }
}
