import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';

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
    return SingleChildScrollView(
      // Wrap with SingleChildScrollView to enable scrolling
      child: Column(
        children: [
          //Error message
          if (jumpOverBusy)
            const Text(
              'You cannot select a time that is already booked',
              style: TextStyle(color: Colors.red),
            ),
          if (jumpOverBusy)
            const SizedBox(
              height: 10,
            ),
          SizedBox(
            width: MediaQuery.of(context).size.width,
            // Set a fixed width for the container
            height: 300,
            child: ListView(
              shrinkWrap: true,
              children: [
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: List.generate(24, (index) {
                    final now = DateTime.now();
                    final time = DateTime(
                      now.year,
                      now.month,
                      now.day,
                      index,
                    );
                    return FittedBox(
                      fit: BoxFit.scaleDown, // This scales the content to fit
                      child: _buildChip(time),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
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
        ? kSecondaryColor
        : _isBusy(time)
            ? Colors.red
            : kAccentColor;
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
          style: TextStyle(color: textColor),
        ),
      ),
    );
  }
}
