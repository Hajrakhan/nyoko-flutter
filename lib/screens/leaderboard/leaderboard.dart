import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/leaderboard.dart';
import 'package:nyoko/screens/leaderboard/widgets/topthree.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class LeaderBoardScreen extends StatefulWidget {
  static const routeName = '/leaderboard';

  const LeaderBoardScreen({super.key});

  @override
  State<LeaderBoardScreen> createState() => _LeaderBoardScreenState();
}

class _LeaderBoardScreenState extends State<LeaderBoardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: TopBar(title: "NYOKO", logedIn: true)),
      body: SingleChildScrollView(
        child: Consumer<LeaderboardProvider>(
          builder: (context, leaderboard, child) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TopThreeLeaderBoard(
                    //top three results from leaderboard.leaderboard.data list of data leave only the first three if are three else do what available
                    topThreePhotographers:
                        leaderboard.leaderboard.data.length >= 3
                            ? leaderboard.leaderboard.data.sublist(0, 3)
                            : leaderboard.leaderboard.data),
                //other 10 users
                //other users
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Other Users',
                    style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                //Devider between the title and the list
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    height: 1,
                    color: Colors.white,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: leaderboard.leaderboard.data.length >= 3
                        ? leaderboard.leaderboard.data.length - 3
                        : 0,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: index == 0
                                ? ColorConsts.kCardsColor
                                : index == 1
                                    ? Colors.grey
                                    : index == 2
                                        ? Colors.brown
                                        : Colors.blue),
                        child: ListTile(
                          style: ListTileStyle.list,
                          visualDensity: VisualDensity.compact,
                          splashColor: ColorConsts.kCardsColor,
                          leading: CircleAvatar(
                            backgroundColor: Colors.white,
                            child: Text(
                              '${index + 4}',
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ),
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${leaderboard.leaderboard.data[index].photographer.firstName!} ${leaderboard.leaderboard.data[index].photographer.lastName!}',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall!
                                    .copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Text(
                                leaderboard.leaderboard.data[index].photographer
                                    .homeLocation,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall!
                                    .copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                          trailing: Text(
                            '${index + 4}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall!
                                .copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
