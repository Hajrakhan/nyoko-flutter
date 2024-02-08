import 'dart:convert';
import 'dart:io';

import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/announcement.dart';

class AnnouncementsData {
  static Future<List<AnnouncementModel>> getAnnouncements(
      {int offset = 0, int limit = 10}) async {
    print('');
    try {
      final response = await ApiWrapper.get(
          '/notification/announcements/?offset=$offset&limit=$limit');
      if (response.statusCode == 200) {
        final List<AnnouncementModel> announcements = [];
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        for (var element in data) {
          announcements.add(AnnouncementModel.fromMap(element));
        }
        return announcements;
      } else {
        throw Exception('Failed to load announcements');
      }
    } catch (e, s) {
      throw Exception(e);
    }
  }
}
