import 'package:hive/hive.dart';

part 'mood_log_model.g.dart';

@HiveType(typeId: 4)
class MoodLogModel extends HiveObject {
  @HiveField(0)
  int moodScore; // 1-5

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  String? note;

  MoodLogModel({
    required this.moodScore,
    required this.date,
    this.note,
  });
}
