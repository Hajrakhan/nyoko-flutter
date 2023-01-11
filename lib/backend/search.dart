import 'dart:convert';

import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/file.dart';
import 'package:nyoko/models/searched.dart';

class SearchData {
  //search for photographers
  Future<List<SearchedModel>> searchPhotographers(String search,
      {String? date}) async {
    final response = await ApiWrapper.get('/search/$search/$date');
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      List<SearchedModel> searched = [];
      for (var i = 0; i < data.length; i++) {
        searched.add(SearchedModel.fromMap(data[i]));
      }
      return searched;
    } else {
      return [];
    }
  }

  //get Explore photographers
  Future<List<SearchedModel>> getExplorePhotographers() async {
    final response = await ApiWrapper.get('/search/recomended');
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      List<SearchedModel> searched = [];
      for (var i = 0; i < data.length; i++) {
        searched.add(SearchedModel.fromMap(data[i]));
      }
      return searched;
    } else {
      return [];
    }
  }

  //get featured images
  Future<List<FileModel>> getFeaturedImages() async {
    final response = await ApiWrapper.get('/search/featuredimages');
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      List<FileModel> featured = [];
      for (var i = 0; i < data.length; i++) {
        featured.add(FileModel.fromMap(data[i]));
      }
      return featured;
    } else {
      return [];
    }
  }
}
