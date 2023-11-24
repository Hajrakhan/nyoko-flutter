import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/providers/leaderboard.dart';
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
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Consumer<LeaderboardProvider>(
          builder: (context, LeaderboardProvider leaderboard, child) {
            //if leaderboard is null
            if (leaderboard.leaderboard == null ||
                leaderboard.leaderboard!.data.isEmpty) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 22, vertical: 9),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ColorConsts.kCardsColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(right: 8, top: 8, bottom: 8),

                      // padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 1,
                            child: Text(
                              'RANK',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: ColorConsts.kBodyTextColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              textAlign: TextAlign.center,
                              'NAME',
                              style: TextStyle(
                                color: ColorConsts.kBodyTextColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              textAlign: TextAlign.center,
                              'REVENUE',
                              style: TextStyle(
                                color: ColorConsts.kBodyTextColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Center(
                      child: SizedBox(
                        height: 100,
                        width: 100,
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  ],
                ),
              );
            } else {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 22, vertical: 9),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ColorConsts.kCardsColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(right: 8, top: 8, bottom: 8),

                      // padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 1,
                            child: Text(
                              'RANK',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: ColorConsts.kBodyTextColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: leaderboard.leaderboard.data.length,
                          itemBuilder: (context, index) {
                            return Container(
                                margin:
                                    const EdgeInsets.only(bottom: 8, right: 5),
                                // padding: const EdgeInsets.symmetric(
                                //     horizontal: 15, vertical: 8),
                                padding:
                                    const EdgeInsets.only(top: 8, bottom: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                      AlignmentConstants.borderRadius),
                                  color: index == 0
                                      ? ColorConsts.kAcceptButtonColor
                                          .withOpacity(0.22)
                                      : index == 1
                                          ? ColorConsts.kPendingButtonColor
                                              .withOpacity(0.22)
                                          : index == 2
                                              ? ColorConsts.kExtraColor
                                                  .withOpacity(0.22)
                                              : Colors.transparent,
                                  border: Border.all(
                                      color: index == 0
                                          ? ColorConsts.kAcceptButtonColor
                                          : index == 1
                                              ? ColorConsts.kPendingButtonColor
                                              : index == 2
                                                  ? ColorConsts.kExtraColor
                                                  : ColorConsts.kBodyTextColor,
                                      width: 1),

                          Expanded(
                            flex: 2,
                            child: Text(
                              textAlign: TextAlign.center,
                              'NAME',
                              style: TextStyle(
                                color: ColorConsts.kBodyTextColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              textAlign: TextAlign.center,
                              'REVENUE',
                              style: TextStyle(
                                color: ColorConsts.kBodyTextColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    leaderboard.leaderboard!.data.isEmpty
                        ? const Center(
                            child: SizedBox(
                              height: 100,
                              width: 100,
                              child: Text(
                                'No data',
                                style: TextStyle(
                                  color: ColorConsts.kBodyTextColor,
                                  fontWeight: FontWeight.bold,

                                ),
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: leaderboard.leaderboard!.data.length,
                            itemBuilder: (context, index) {
                              return Container(
                                  margin: const EdgeInsets.only(
                                      bottom: 8, right: 5),
                                  // padding: const EdgeInsets.symmetric(
                                  //     horizontal: 15, vertical: 8),
                                  padding:
                                      const EdgeInsets.only(top: 8, bottom: 8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(100),
                                    color: index == 0
                                        ? ColorConsts.kAcceptButtonColor
                                            .withOpacity(0.22)
                                        : index == 1
                                            ? ColorConsts.kPendingButtonColor
                                                .withOpacity(0.22)
                                            : index == 2
                                                ? ColorConsts.kExtraColor
                                                    .withOpacity(0.22)
                                                : Colors.transparent,
                                    border: Border.all(
                                        color: index == 0
                                            ? ColorConsts.kAcceptButtonColor
                                            : index == 1
                                                ? ColorConsts
                                                    .kPendingButtonColor
                                                : index == 2
                                                    ? ColorConsts.kExtraColor
                                                    : ColorConsts
                                                        .kBodyTextColor,
                                        width: 1),
                                  ),
                                  child: Row(
                                    // mainAxisAlignment:
                                    // MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        flex: 1,
                                        child: Text(
                                          '${index + 1}',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
                                            fontWeight: FontWeight.w400,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          textAlign: TextAlign.center,
                                          '${leaderboard.leaderboard?.data[index].photographer.firstName.trim()} ${leaderboard.leaderboard?.data[index].photographer.lastName.trim()}',
                                          style: const TextStyle(
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),

                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8),

                                        child: Text(
                                          //currency
                                          textAlign: TextAlign.end,


                                          '${leaderboard.leaderboard.currency} ${leaderboard.leaderboard.data[index].amount.toStringAsFixed(0)}',

                                          style: const TextStyle(
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
                                            fontWeight: FontWeight.w400,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ));
                            },
                          ),
                  ],
                ),
              );
            }
          },
        ),
      ),
    );
  }
}
