import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/transactions.dart';
import 'package:nyoko/models/topten.dart';

class LeaderboardProvider extends ChangeNotifier {
  late TopTenModel _leaderboard;

  TopTenModel get leaderboard => _leaderboard;

  LeaderboardProvider() {
    getLeaderboard();
  }
  Future<TopTenModel> getLeaderboard() async {
    try {
      final leaderboard = await TransactionsBe.getTopTen();
      _leaderboard = leaderboard;
      return leaderboard;
    } catch (e) {
      rethrow;
    }
  }
}
