import 'package:hive/hive.dart';

part 'journal_model.g.dart';

@HiveType(typeId: 5)
class JournalModel extends HiveObject {
  @HiveField(0)
  String content;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  String? title;

  JournalModel({
    required this.content,
    required this.date,
    this.title,
  });
}
