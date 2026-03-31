import 'package:hive/hive.dart';

part 'goal_model.g.dart';

@HiveType(typeId: 6)
class GoalModel extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String description;

  @HiveField(2)
  DateTime targetDate;

  @HiveField(3)
  bool isCompleted;

  @HiveField(4)
  double progress; // 0.0 to 1.0

  GoalModel({
    required this.title,
    required this.description,
    required this.targetDate,
    this.isCompleted = false,
    this.progress = 0.0,
  });
}
