import 'package:hive/hive.dart';

part 'workout_model.g.dart';

@HiveType(typeId: 3)
class WorkoutModel extends HiveObject {
  @HiveField(0)
  String exerciseName;

  @HiveField(1)
  int sets;

  @HiveField(2)
  int reps;

  @HiveField(3)
  int durationMinutes;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  double caloriesBurned;

  WorkoutModel({
    required this.exerciseName,
    required this.sets,
    required this.reps,
    required this.durationMinutes,
    required this.date,
    this.caloriesBurned = 0.0,
  });
}
