import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
// ignore: implementation_imports
import 'package:http/src/streamed_response.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/models/portfolio-images.dart';

class Portfolio {
  //get the portfolio
  static Future<List<PortfolioImage>> getPortfolio() async {
    try {
      final response =
          await ApiWrapper.get('/user/portfolio/', isauthenticated: true);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final List<PortfolioImage> portfolio = [];
        for (var i = 0; i < data.length; i++) {
          portfolio.add(PortfolioImage.fromMap(data[i]));
        }
        return portfolio;
      }
      return [];
    } catch (e) {
      throw Exception(e);
    }
  }

  //delete the portfolio
  static Future<int> deletePortfolio(int id) async {
    try {
      var response = await ApiWrapper.delete('/user/portfolio/?id=$id',
          isauthenticated: true);
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<StreamedResponse> addPortfolio(String? path) async {
    try {
      final response = await ApiWrapper.multipart(
        '/user/portfolio/',
        isauthenticated: true,
        body: {
          'file': path,
        },
      );
      debugPrint(response.reasonPhrase.toString());
      return response;
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<StreamedResponse> addPortfolioWeb(Uint8List? bytes) async {
    try {
      final response = await ApiWrapper.uploadImageByUint8('/user/portfolio/',
          isauthenticated: true,
          imagesBytes: bytes!,
          fieldName: 'file',
          imageName: 'image_${DateTime.now().millisecondsSinceEpoch}.png');
      debugPrint(response.reasonPhrase.toString());
      return response;
    } catch (e, s) {
      throw Exception(e);
    }
  }
}
