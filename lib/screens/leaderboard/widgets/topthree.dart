import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/topten.dart';

class TopThreeLeaderBoard extends StatelessWidget {
  final List<Datum> topThreePhotographers;
  TopThreeLeaderBoard({Key? key, required this.topThreePhotographers})
      : super(key: key);

  // Sample data for the top three photographers

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: ColorConsts.kBackgroundColor,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top 3 Photographers',
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          //Devider between the title and the list
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            height: 1,
            color: Colors.white,
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < topThreePhotographers.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: i == 0
                      ? ColorConsts.kCardsColor
                      : ColorConsts.kCardsColor),
              child: ListTile(
                style: ListTileStyle.list,
                visualDensity: VisualDensity.compact,
                splashColor: ColorConsts.kCardsColor,
                leading: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${topThreePhotographers[i].photographer.firstName} ${topThreePhotographers[i].photographer.lastName}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${topThreePhotographers[i].photographer.homeLocation}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                trailing: Text(
                  i == 0
                      ? '🥇'
                      : i == 1
                          ? '🥈'
                          : '🥉',
                  style: const TextStyle(fontSize: 24),
                ),
                tileColor: ColorConsts.kCardsColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              ),
            ),
        ],
      ),
    );
  }
}
