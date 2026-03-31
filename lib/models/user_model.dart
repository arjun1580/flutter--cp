import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  int age;

  @HiveField(2)
  double weight;

  @HiveField(3)
  List<String> goals;

  @HiveField(4)
  bool isOnboarded;

  @HiveField(5)
  int xp;

  @HiveField(6)
  int level;

  UserModel({
    required this.name,
    required this.age,
    required this.weight,
    required this.goals,
    this.isOnboarded = false,
    this.xp = 0,
    this.level = 1,
  });

  int get nextLevelXp => level * 1000;
}
