import 'package:flutter/cupertino.dart';

class Portfolio_P with ChangeNotifier {
  List<String> _portfolio = [];

  List<String> get portfolio {
    return [..._portfolio];
  }

  void addPortfolio(String url) {
    _portfolio.add(url);
    notifyListeners();
  }

  void removePortfolio(String url) {
    _portfolio.remove(url);
    notifyListeners();
  }
}
