import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/announcements.dart';
import 'package:nyoko/models/announcement.dart';

class AnoouncementP with ChangeNotifier {
  List<AnnouncementModel> _announcements = [];
  List<AnnouncementModel> get announcements => _announcements;

  void addAnnouncement(AnnouncementModel announcement) {
    _announcements.add(announcement);
    notifyListeners();
  }

  void removeAnnouncement(AnnouncementModel announcement) {
    _announcements.remove(announcement);
    notifyListeners();
  }

  void clearAnnouncements() {
    _announcements.clear();
    notifyListeners();
  }

  void addAnnouncements(List<AnnouncementModel> announcements) {
    _announcements.addAll(announcements);
    notifyListeners();
  }

  void removeAnnouncements(List<AnnouncementModel> announcements) {
    _announcements.removeWhere((element) => announcements.contains(element));
    notifyListeners();
  }

  void setAnnouncements(List<AnnouncementModel> announcements) {
    _announcements = announcements;
    notifyListeners();
  }

  void updateAnnouncement(AnnouncementModel announcement) {
    final index =
        _announcements.indexWhere((element) => element.id == announcement.id);
    if (index != -1) {
      _announcements[index] = announcement;
      notifyListeners();
    }
  }

  AnoouncementP() {
    fetchAnnouncements(limit: 10, offset: 0);
  }
  Future<void> fetchAnnouncements(
      {required int offset, required int limit}) async {
    final announcements =
        await AnnouncementsData.getAnnouncements(offset: offset, limit: limit);
    setAnnouncements(announcements);
  }
}
