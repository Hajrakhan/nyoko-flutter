import 'package:flutter/material.dart';

class TimeRangePickCustom extends StatefulWidget {
  final DateTime selectedDate;
  final List<DateTime> busyHours;
  final void Function(DateTime, DateTime) onDateRangeSelected;

  const TimeRangePickCustom({super.key, 
    required this.selectedDate,
    required this.busyHours,
    required this.onDateRangeSelected,
  });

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
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));
    final allTimes = List.generate(end.difference(start).inHours,
        (index) => start.add(Duration(hours: index)));
    final times =
        allTimes.where((time) => time.isAfter(now) && !_isBusy(time)).toList();
    final rows = List<Widget>.generate(
      times.length,
      (index) {
        return _buildChip(times[index]);
      },
    ).toList();

    return rows;
  }

  bool _isBusy(DateTime time) {
    return widget.busyHours.any((busyTime) {
      final start = busyTime;
      final end = busyTime.add(const Duration(hours: 1));
      return time.isAfter(start) && time.isBefore(end);
    });
  }

  @override
  Widget build(BuildContext context) {
    _start = widget.selectedDate;
    return SizedBox(
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: _buildChips(),
        ),
      ),
    );
  }

  Widget _buildChip(DateTime time) {
    final isSelected = _start != null &&
        _end != null &&
        time.isAfter(_start!) &&
        time.isBefore(_end!);
    final isInRange = _isInRange(time);
    final label = '${time.hour.toString().padLeft(2, '0')}:00';
    final color = isSelected
        ? Colors.blue
        : _isBusy(time)
            ? Colors.red
            : Colors.green;
    final textColor = isSelected ? Colors.white : Colors.black;
    return TextButton(
      onPressed: isInRange
          ? () {
              setState(() {
                //if any of busy hour _isInRange is true dont do selection
                if (_isBusy(time)) {
                  return;
                }
                if (_start == null) {
                  _start = time;
                  _end = null;
                } else if (_end == null) {
                  if (_start!.isBefore(time)) {
                    //if start date is in betwen the last hourt the like 11:20 then move the start date to 12:00
                    _end = time;
                  } else {
                    _end = _start;
                    _start = time;
                  }
                } else {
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
        shape: MaterialStateProperty.all(const StadiumBorder()),
      ),
      child: Text(
        label,
        style: TextStyle(color: textColor),
      ),
    );
  }
}
