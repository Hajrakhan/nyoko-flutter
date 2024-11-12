import 'dart:js' if (dart.library.io) 'package:nyoko/Utils/random.dart' as js;

class WebFunctions {
  open(String url) {
    js.context.callMethod('open', [url]);
  }
}
