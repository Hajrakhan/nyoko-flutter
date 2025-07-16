import 'package:flutter/material.dart';

class LocationDetailScreen extends StatelessWidget {
  const LocationDetailScreen({Key? key, required this.slug}) : super(key: key);

  final String slug;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Location Details'),
      ),
      body: const Center(
        child: Text('Location details will go here.'),
      ),
    );
  }
}
