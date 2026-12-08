import 'package:freezed_annotation/freezed_annotation.dart';

part 'routine.freezed.dart';

@freezed
abstract class Routine with _$Routine {
  const factory Routine({required String routineId, required String name}) =
      _Routine;
}
