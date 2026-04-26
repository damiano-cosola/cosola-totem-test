import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LiveClock extends StatefulWidget {
  final Color color;
  final double fontSize;
  final bool showDate;

  const LiveClock({
    super.key,
    this.color = Colors.white,
    this.fontSize = 22,
    this.showDate = true,
  });

  @override
  State<LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<LiveClock> {
  late Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('HH:mm:ss').format(_now);
    final date = DateFormat('EEEE d MMMM y', 'it_IT').format(_now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          time,
          style: TextStyle(
            fontSize: widget.fontSize,
            fontWeight: FontWeight.w600,
            color: widget.color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (widget.showDate)
          Text(
            date,
            style: TextStyle(
              fontSize: widget.fontSize * 0.55,
              color: widget.color.withOpacity(0.8),
            ),
          ),
      ],
    );
  }
}
