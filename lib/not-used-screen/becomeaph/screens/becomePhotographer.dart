import 'package:flutter/material.dart';
import 'package:nyoko/not-used-screen/becomeaph/screens/become-photo-app.dart';
import 'package:nyoko/not-used-screen/becomeaph/screens/become-photographer-web.dart';

class BecomePhotographerScreen extends StatefulWidget {
  const BecomePhotographerScreen({
    super.key,
  });

  @override
  State<BecomePhotographerScreen> createState() =>
      _BecomePhotographerScreenState();
}

class _BecomePhotographerScreenState extends State<BecomePhotographerScreen> {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 900) {
        return BecomePhotographerScreenWeb();
      } else {
        return BecomePhotographerScreenApp();
      }
    });
  }
}
