import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';
import '../models/addiction_model.dart';
import '../models/workout_model.dart';
import '../models/mood_log_model.dart';
import '../models/journal_model.dart';
import '../models/goal_model.dart';
import '../models/user_profile.dart';

class LocalDbService {
  static const String userBoxName = 'userBox';
  static const String profileBoxName = 'profileBox';
  static const String addictionBoxName = 'addictionBox';
  static const String workoutBoxName = 'workoutBox';
  static const String moodBoxName = 'moodBox';
  static const String journalBoxName = 'journalBox';
  static const String goalBoxName = 'goalBox';
  static const String punishmentsBoxName = 'punishmentsBox';

  Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(UserModelAdapter());
    Hive.registerAdapter(AddictionTypeAdapter());
    Hive.registerAdapter(AddictionLogModelAdapter());
    Hive.registerAdapter(WorkoutModelAdapter());
    Hive.registerAdapter(MoodLogModelAdapter());
    Hive.registerAdapter(JournalModelAdapter());
    Hive.registerAdapter(GoalModelAdapter());
    Hive.registerAdapter(UserProfileAdapter());

    await Hive.openBox<UserModel>(userBoxName);
    await Hive.openBox<UserProfile>(profileBoxName);
    await Hive.openBox<AddictionLogModel>(addictionBoxName);
    await Hive.openBox<WorkoutModel>(workoutBoxName);
    await Hive.openBox<MoodLogModel>(moodBoxName);
    await Hive.openBox<JournalModel>(journalBoxName);
    await Hive.openBox<GoalModel>(goalBoxName);
    await Hive.openBox<DateTime>(punishmentsBoxName); // Map<String, DateTime> for packageName -> lockExpiry
  }

  Box<UserModel> getUserBox() => Hive.box<UserModel>(userBoxName);
  Box<UserProfile> getProfileBox() => Hive.box<UserProfile>(profileBoxName);
  Box<DateTime> getPunishmentsBox() => Hive.box<DateTime>(punishmentsBoxName);

  UserModel? getUser() {
    final box = getUserBox();
    if (box.isEmpty) return null;
    return box.getAt(0);
  }

  Future<void> saveUser(UserModel user) async {
    final box = getUserBox();
    if (box.isEmpty) {
      await box.add(user);
    } else {
      await box.putAt(0, user);
    }
  }

  UserProfile? getProfile() {
    final box = getProfileBox();
    if (box.isEmpty) return null;
    return box.getAt(0);
  }

  Future<void> saveProfile(UserProfile profile) async {
    final box = getProfileBox();
    if (box.isEmpty) {
      await box.add(profile);
    } else {
      await box.putAt(0, profile);
    }
  }

  // Punishments
  Future<void> lockApp(String packageName, Duration duration) async {
    final box = getPunishmentsBox();
    await box.put(packageName, DateTime.now().add(duration));
  }

  bool isAppLocked(String packageName) {
    final box = getPunishmentsBox();
    final expiry = box.get(packageName);
    if (expiry == null) return false;
    if (DateTime.now().isAfter(expiry)) {
      box.delete(packageName);
      return false;
    }
    return true;
  }

  List<String> getLockedApps() {
    final box = getPunishmentsBox();
    final now = DateTime.now();
    return box.keys
        .where((key) => box.get(key)!.isAfter(now))
        .cast<String>()
        .toList();
  }

  // Other CRUDs...
  Box<AddictionLogModel> getAddictionBox() => Hive.box<AddictionLogModel>(addictionBoxName);
  Box<WorkoutModel> getWorkoutBox() => Hive.box<WorkoutModel>(workoutBoxName);
  Box<MoodLogModel> getMoodBox() => Hive.box<MoodLogModel>(moodBoxName);
  Box<JournalModel> getJournalBox() => Hive.box<JournalModel>(journalBoxName);
  Box<GoalModel> getGoalBox() => Hive.box<GoalModel>(goalBoxName);

  List<WorkoutModel> getWorkouts() => getWorkoutBox().values.toList();
  List<MoodLogModel> getMoodLogs() => getMoodBox().values.toList();
  List<JournalModel> getJournalEntries() => getJournalBox().values.toList();
  List<GoalModel> getGoals() => getGoalBox().values.toList();

  Future<void> addAddictionLog(AddictionLogModel log) async => await getAddictionBox().add(log);
  Future<void> addWorkout(WorkoutModel workout) async => await getWorkoutBox().add(workout);
  Future<void> addMoodLog(MoodLogModel log) async => await getMoodBox().add(log);
  Future<void> addJournalEntry(JournalModel entry) async => await getJournalBox().add(entry);
  Future<void> addGoal(GoalModel goal) async => await getGoalBox().add(goal);
}
