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
      _leaderboard = await TransactionsBe.getTopTen();
      // LocalStorage storage = LocalStorage('nyoko');
      //if i am logged in search for my position in the leaderboard and add it to the model
      // if (storage.getItem('email') != null) {
      //   //find my position
      //   int myPosition = _leaderboard!.data.indexWhere((element) =>
      //       element.photographer.email == storage.getItem('email'));
      //   if (myPosition != -1) {
      //     _leaderboard!.rank = myPosition + 1;
      //     _leaderboard!.amount = _leaderboard!.data[myPosition].amount;
      //   }
      // }
      isLoading = false;
    } catch (e) {
      rethrow;
    }
  }
}
