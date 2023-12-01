import 'package:flutter/foundation.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/transactions.dart';
import 'package:nyoko/models/topten.dart';

class LeaderboardProvider extends ChangeNotifier {
  TopTenModel? _leaderboard;
  bool getIsLoading = false;

  TopTenModel? get leaderboard {
    return _leaderboard;
  }

  LeaderboardProvider() {
    getLeaderboard();
  }
  Future<TopTenModel> getLeaderboard() async {
    try {
      final leaderboard = await TransactionsBe.getTopTen();
      LocalStorage storage = LocalStorage('nyoko');
      _leaderboard = leaderboard;
      //if i am logged in search for my position in the leaderboard and add it to the model
      if (storage.getItem('email') != null) {
        //find my position
        int myPosition = _leaderboard!.data.indexWhere((element) =>
            element.photographer.email == storage.getItem('email'));
        if (myPosition != -1) {
          _leaderboard!.rank = myPosition + 1;
          _leaderboard!.amount = _leaderboard!.data[myPosition].amount;
        }
      }
      return leaderboard;
    } catch (e) {
      rethrow;
    }
  }
}
