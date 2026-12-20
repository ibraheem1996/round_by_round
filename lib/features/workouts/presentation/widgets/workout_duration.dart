import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../domain/workout_session.dart';

String formatWorkoutDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes % 60;
  final seconds = duration.inSeconds % 60;

  return [
    if (hours > 0) '${hours}h',
    if (minutes > 0) '${minutes}min',
    if (seconds > 0 || duration.inSeconds == 0) '${seconds}s',
  ].join(' ');
}

class WorkoutDuration extends StatefulWidget {
  const WorkoutDuration({required this.session, this.style, super.key});

  final WorkoutSession session;
  final TextStyle? style;

  @override
  State<WorkoutDuration> createState() => _WorkoutDurationState();
}

class _WorkoutDurationState extends State<WorkoutDuration> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (widget.session.isTimerRunning) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = widget.session.elapsedAt(DateTime.now());
    return Text(
      formatWorkoutDuration(elapsed),
      textDirection: TextDirection.ltr,
      style: widget.style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}
