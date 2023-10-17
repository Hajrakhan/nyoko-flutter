import 'dart:convert';
import 'package:flutter/cupertino.dart';
// ignore: implementation_imports
import 'package:http/src/streamed_response.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/models/portfolio.dart';
import 'package:nyoko/Utils/api.dart';

class Portfolio {
  //get the portfolio
  static Future<List<PortfolioModel>> getPortfolio() async {
    final response =
        await ApiWrapper.get('/user/portfolio/', isauthenticated: true);
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      final List<PortfolioModel> portfolio = [];
      for (var i = 0; i < data.length; i++) {
        portfolio.add(PortfolioModel.fromMap(data[i]));
      }
      return portfolio;
    }
    return [];
  }

  //delete the portfolio
  static Future<int> deletePortfolio(int id) async {
    var response = await ApiWrapper.delete('/user/portfolio/?id=$id',
        isauthenticated: true);
    return response.statusCode;
  }

  static Future<StreamedResponse> addPortfolio(String? path) async {
    final response = await ApiWrapper.multipart(
      '/user/portfolio/',
      isauthenticated: true,
      body: {
        'file': path,
      },
    );
    debugPrint(response.reasonPhrase.toString());
    return response;
  }
}
