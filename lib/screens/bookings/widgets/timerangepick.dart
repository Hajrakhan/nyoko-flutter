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
    final times =
        allTimes.where((time) => time.isAfter(now) && !_isBusy(time)).toList();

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
      child: Container(
        width: MediaQuery.of(context)
            .size
            .width, // Set a fixed width for the container
        child: Wrap(
          spacing: 4.0,
          runSpacing: 4.0,
          alignment: WrapAlignment.start, // Align chips to the start of the row
          children: _buildChips(),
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
                if (_start == null && _end == null) {
                  _start = time;
                } else if (_start != null && _end == null) {
                  if (time.isAfter(_start!)) {
                    _end = time;
                  } else {
                    _end = _start;
                    _start = time;
                  }
                } else {
                  // Both _start and _end are already set, so we clear _end
                  _start = time;
                  _end = null;
                }
              });
              if (_start != null && _end != null) {
                widget.onDateRangeSelected(_start!, _end!);
              }
            }
          : null,
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(color),
        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 0.0),
        child: Text(
          label,
          style: TextStyle(color: textColor),
        ),
      ),
    );
  }
}
