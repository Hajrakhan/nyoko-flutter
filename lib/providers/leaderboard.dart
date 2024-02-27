import 'package:flutter/foundation.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/transactions.dart';
import 'package:nyoko/models/topten.dart';

class LeaderboardProvider extends ChangeNotifier {
  TopTenModel? _leaderboard;
  bool isLoading = false;

  TopTenModel? get leaderboard {
    return _leaderboard;
  }

  LeaderboardProvider() {
    getLeaderboard();
  }
  Future<void> getLeaderboard() async {
    isLoading = true;
    try {
      TransactionsBe.getTopTen().then((value) {
        _leaderboard = value;
        isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      isLoading = false;

      rethrow;
    }
  }
}
