import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ViewPackage extends StatefulWidget {
  const ViewPackage({super.key});

  @override
  State<ViewPackage> createState() => _ViewPackageState();
}

class _ViewPackageState extends State<ViewPackage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('View Package'),
      ),
      body: Center(
        child: Text('View Package'),
      ),
    );
  }
}
