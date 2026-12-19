import 'dart:async';

import 'package:flutter/widgets.dart';

class WorkoutDuration extends StatefulWidget {
  const WorkoutDuration({required this.startedAt, this.style, super.key});

  final DateTime startedAt;
  final TextStyle? style;

  @override
  State<WorkoutDuration> createState() => _WorkoutDurationState();
}

class _WorkoutDurationState extends State<WorkoutDuration> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = DateTime.now().difference(widget.startedAt);
    final duration = elapsed.isNegative ? Duration.zero : elapsed;
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return Text(
      '$hours:$minutes:$seconds',
      textDirection: TextDirection.ltr,
      style: widget.style,
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}
