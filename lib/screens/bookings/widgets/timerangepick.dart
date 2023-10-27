import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';

class TimeRangePickCustom extends StatefulWidget {
  final DateTime selectedDate;
  final List<DateTime> busyHours;
  final void Function(DateTime, DateTime) onDateRangeSelected;

  const TimeRangePickCustom({
    Key? key,
    required this.selectedDate,
    required this.busyHours,
    required this.onDateRangeSelected,
  }) : super(key: key);

  @override
  _TimeRangePickCustomState createState() => _TimeRangePickCustomState();
}

class _TimeRangePickCustomState extends State<TimeRangePickCustom> {
  DateTime? _start;
  DateTime? _end;
  bool jumpOverBusy = false;
  bool _isInRange(DateTime time) {
    if (_start == null || _end == null) {
      return true;
    }
    return time.isBefore(_start!) || time.isAfter(_end!);
  }

  List<Widget> _buildChips() {
    // Create a list of all possible times in the day, starting at the top of the hour.
    final now = DateTime.now();
    var start = widget.selectedDate;
    //if the selected date is today, start from the next hour
    if (start.day == now.day) {
      start.add(const Duration(hours: 1));
    } else {
      //if the selected date is not today, start from 12am to 11pm
      //reset the time to 12 am
      start = DateTime(start.year, start.month, start.day, 00, 00);
    }
    //only show the chips to the midnight of the selected date
    final end = DateTime(start.year, start.month, start.day, 23, 59);

    final allTimes = List.generate(end.difference(start).inHours,
        (index) => start.add(Duration(hours: index)));

    // Filter out busy times and times in the past.
    final times = allTimes.where((time) => time.isAfter(now));

    // Build a list of chips.
    final chips = times.map<Widget>(_buildChip).toList();

    return chips;
  }

  bool _isBusy(DateTime time) {
    return widget.busyHours.any((busyTime) {
      final start = busyTime;
      final end = busyTime.add(const Duration(hours: 1));
      return time.isAfter(start) && time.isBefore(end);
    });
  }

  @override
  void initState() {
    super.initState();
    _start = null;
    _end = null;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: ColorConsts.kCardsColor,
      insetPadding: const EdgeInsets.all(16),
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: 1,
          itemBuilder: (context, index) {
            return Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Select Time',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _buildChips(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text('Cancel',
                            style: TextStyle(color: Colors.white)),
                        style: ButtonStyle(
                          backgroundColor: MaterialStateProperty.all(
                            Colors.black,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 16,
                      ),
                      TextButton(
                        onPressed: _start != null && _end != null
                            ? () {
                                widget.onDateRangeSelected(_start!, _end!);
                                Navigator.pop(context);
                              }
                            : null,
                        child: const Text('Done',
                            style: TextStyle(color: Colors.black)),
                        style: ButtonStyle(
                          backgroundColor: MaterialStateProperty.all(
                            ColorConsts.kHeadingsAndLogosColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildChip(DateTime time) {
    final bool isSelected = _start != null &&
            _end != null &&
            time.isAfter(_start!) &&
            time.isBefore(_end!) ||
        _start == time ||
        _end == time;
    final bool isInRange = _isInRange(time);
    final String label = '${time.hour.toString().padLeft(2, '0')}:00';
    final Color color = isSelected
        ? ColorConsts.kHeadingsAndLogosColor
        : _isBusy(time)
            ? Colors.red
            : ColorConsts.kCardsColor;
    final Color textColor = isSelected ? Colors.black : Colors.white;
    return ElevatedButton(
      onPressed: isInRange
          ? () {
              setState(() {
                if (_isBusy(time)) {
                  return;
                }
                if (_start == null && _end == null && !_isBusy(time)) {
                  _start = time;
                } else if (_start != null && _end == null && !_isBusy(time)) {
                  //if there is any busy time between the start and end time, then do not set the end time
                  for (var bt in widget.busyHours) {
                    if (bt.isAfter(_start!) && bt.isBefore(time)) {
                      jumpOverBusy = true;
                      _start = time;
                      return;
                    }
                  }
                  if (time.isAfter(_start!)) {
                    for (var bt in widget.busyHours) {
                      if (bt.isAfter(_start!) && bt.isBefore(time)) {
                        jumpOverBusy = true;
                        _start = time;
                        return;
                      }
                    }
                    _end = time;
                  } else {
                    _end = _start;
                    _start = time;
                  }
                } else {
                  // Both _start and _end are already set, so we clear _end
                  if (_start != time) {
                    _start = time;
                    _end = null;
                  }
                }
              });
              if (_start != null && _end != null) {
                widget.onDateRangeSelected(_start!, _end!);
                Navigator.pop(context);
              }
            }
          : null,
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(color),
        shape: MaterialStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 0.0, horizontal: 0.0),
        child: Text(
          label,
          style: TextStyle(color: ColorConsts.kBodyTextColor),
        ),
      ),
    );
  }
}
