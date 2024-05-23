import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/portfolio.dart';
import 'package:nyoko/models/portfolio.dart';

class Portfolio_P with ChangeNotifier {
  LocalStorage storage = LocalStorage('nyoko');
  final List<PortfolioModel> _portfolio = [];
  bool _isSelected = false;
  late XFile _pf;
  List<PortfolioModel> get getPortfolio {
    return [..._portfolio.reversed.toList()];
  }

  bool get getIsSelected {
    return _isSelected;
  }

  XFile get getPf {
    return _pf;
  }

  void setPf(XFile value) {
    _pf = value;
    notifyListeners();
  }

  void setIsSelected(bool value) {
    _isSelected = value;
    notifyListeners();
  }

  void addPortfolio(PortfolioModel pf) {
    _portfolio.add(pf);
    notifyListeners();
  }

  void clearPortfolio() {
    _portfolio.clear();
  }

  Future<void> getPortfolioBe() async {
    final response = await Portfolio.getPortfolio();
    clearPortfolio();
    for (var i = 0; i < response.length; i++) {
      _portfolio.add(response[i]);
    }
    notifyListeners();
  }

  //delete the portfolio

  //add the portfolio
}
