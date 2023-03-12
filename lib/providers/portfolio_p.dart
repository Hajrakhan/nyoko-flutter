import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/portfolio.dart';
import 'package:nyoko/models/portfolio.dart';

class Portfolio_P with ChangeNotifier {
  LocalStorage storage = LocalStorage('nyoko');
  List<PortfolioModel> _portfolio = [];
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

  void removePortfolio(String id) {
    _portfolio.removeWhere((element) => element.id.toString() == id);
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
  Future<void> deletePortfolio(int id) async {
    await Portfolio.deletePortfolio(id).then((value) => {
          if (value == 200) {removePortfolio(id.toString())}
        });
  }

  //add the portfolio
  Future<int> addPortfolioBe(XFile pf) async {
    var response = await Portfolio.addPortfolio(pf);
    //if the portfolio is added successfully
    if (response.statusCode == 201) {
      getPortfolioBe();
    }
    return response.statusCode;
  }
}
