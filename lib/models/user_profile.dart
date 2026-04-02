import 'package:hive/hive.dart';

part 'user_profile.g.dart';

@HiveType(typeId: 7)
class UserProfile extends HiveObject {
  @HiveField(0)
  String profileType; // 'social_media', 'gaming', 'late_night', 'adult'

  @HiveField(1)
  List<String> monitoredApps;

  @HiveField(2)
  Map<String, int> appLimits; // package -> daily limit in minutes

  @HiveField(3)
  String interventionMode; // 'gentle', 'strict', 'punishment'

  @HiveField(4)
  int sleepStartHour;

  @HiveField(5)
  int sleepStartMinute;

  @HiveField(6)
  int sleepEndHour;

  @HiveField(7)
  int sleepEndMinute;

  @HiveField(8)
  bool aiCoachEnabled;

  UserProfile({
    required this.profileType,
    required this.monitoredApps,
    required this.appLimits,
    required this.interventionMode,
    this.sleepStartHour = 23,
    this.sleepStartMinute = 0,
    this.sleepEndHour = 7,
    this.sleepEndMinute = 0,
    this.aiCoachEnabled = true,
  });
}
