import 'package:hive/hive.dart';

part 'addiction_model.g.dart';

@HiveType(typeId: 1)
enum AddictionType {
  @HiveField(0)
  smoking,
  @HiveField(1)
  alcohol,
  @HiveField(2)
  screenTime,
  @HiveField(3)
  gaming,
}

@HiveType(typeId: 2)
class AddictionLogModel extends HiveObject {
  @HiveField(0)
  AddictionType type;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  bool relapsed;

  @HiveField(3)
  double quantity; // e.g., number of cigarettes, hours of screen time

  @HiveField(4)
  String? note;

  AddictionLogModel({
    required this.type,
    required this.date,
    required this.relapsed,
    this.quantity = 0.0,
    this.note,
  });
}
