import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/local_db_service.dart';
import '../services/notification_service.dart';
import '../services/sqlite_service.dart';
import '../services/friction_service.dart';
import '../services/punishment_manager.dart';
import '../services/usage_tracker_service.dart';
import '../services/gamification_engine.dart';
import '../models/user_model.dart';
import '../models/addiction_model.dart';
import '../models/workout_model.dart';
import '../models/mood_log_model.dart';
import '../models/journal_model.dart';
import '../models/goal_model.dart';

// --- Base Services ---
final dbServiceProvider = Provider((ref) => LocalDbService());
final sqliteServiceProvider = Provider((ref) => SqliteService());
final notificationServiceProvider = Provider((ref) => NotificationService());

// --- Logic Services ---
final gamificationEngineProvider = Provider((ref) {
  final db = ref.watch(dbServiceProvider);
  return GamificationEngine(db);
});

final punishmentManagerProvider = Provider((ref) {
  final notifications = ref.watch(notificationServiceProvider);
  final db = ref.watch(dbServiceProvider);
  final gamification = ref.watch(gamificationEngineProvider);
  return PunishmentManager(notifications, gamification, db);
});

final frictionServiceProvider = Provider((ref) {
  final db = ref.watch(dbServiceProvider);
  final punishmentManager = ref.watch(punishmentManagerProvider);
  return FrictionService(db, punishmentManager);
});

final usageTrackerProvider = Provider((ref) {
  final hive = ref.watch(dbServiceProvider);
  final sqlite = ref.watch(sqliteServiceProvider);
  return UsageTrackerService(ref, hive, sqlite);
});

// --- State Notifiers ---

final userProvider = StateNotifierProvider<UserNotifier, UserModel?>((ref) {
  final db = ref.watch(dbServiceProvider);
  return UserNotifier(db);
});

class UserNotifier extends StateNotifier<UserModel?> {
  final LocalDbService _db;
  UserNotifier(this._db) : super(null) {
    state = _db.getUser();
  }

  Future<void> saveUser(UserModel user) async {
    await _db.saveUser(user);
    state = user;
  }
}

final addictionLogsProvider = StateNotifierProvider<AddictionNotifier, List<AddictionLogModel>>((ref) {
  final db = ref.watch(dbServiceProvider);
  return AddictionNotifier(db);
});

class AddictionNotifier extends StateNotifier<List<AddictionLogModel>> {
  final LocalDbService _db;
  AddictionNotifier(this._db) : super([]) {
    state = _db.getAddictionBox().values.toList();
  }

  Future<void> addLog(AddictionLogModel log) async {
    await _db.addAddictionLog(log);
    state = [...state, log];
  }

  int getStreak(AddictionType type) {
    final logs = state.where((l) => l.type == type).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    if (logs.isEmpty) return 0;
    
    int streak = 0;
    DateTime today = DateTime.now();
    DateTime checkDate = DateTime(today.year, today.month, today.day);

    for (var log in logs) {
      DateTime logDate = DateTime(log.date.year, log.date.month, log.date.day);
      if (log.relapsed) break;
      if (logDate.isBefore(checkDate.subtract(Duration(days: streak + 1)))) break;
      streak++;
    }
    return streak;
  }
}

final workoutProvider = StateNotifierProvider<WorkoutNotifier, List<WorkoutModel>>((ref) {
  final db = ref.watch(dbServiceProvider);
  return WorkoutNotifier(db);
});

class WorkoutNotifier extends StateNotifier<List<WorkoutModel>> {
  final LocalDbService _db;
  WorkoutNotifier(this._db) : super([]) {
    state = _db.getWorkouts();
  }

  Future<void> addWorkout(WorkoutModel workout) async {
    await _db.addWorkout(workout);
    state = [...state, workout];
  }
}

final moodProvider = StateNotifierProvider<MoodNotifier, List<MoodLogModel>>((ref) {
  final db = ref.watch(dbServiceProvider);
  return MoodNotifier(db);
});

class MoodNotifier extends StateNotifier<List<MoodLogModel>> {
  final LocalDbService _db;
  MoodNotifier(this._db) : super([]) {
    state = _db.getMoodLogs();
  }

  Future<void> addMood(MoodLogModel log) async {
    await _db.addMoodLog(log);
    state = [...state, log];
  }
}

final journalProvider = StateNotifierProvider<JournalNotifier, List<JournalModel>>((ref) {
  final db = ref.watch(dbServiceProvider);
  return JournalNotifier(db);
});

class JournalNotifier extends StateNotifier<List<JournalModel>> {
  final LocalDbService _db;
  JournalNotifier(this._db) : super([]) {
    state = _db.getJournalEntries();
  }

  Future<void> addEntry(JournalModel entry) async {
    await _db.addJournalEntry(entry);
    state = [...state, entry];
  }
}

final goalProvider = StateNotifierProvider<GoalNotifier, List<GoalModel>>((ref) {
  final db = ref.watch(dbServiceProvider);
  return GoalNotifier(db);
});

class GoalNotifier extends StateNotifier<List<GoalModel>> {
  final LocalDbService _db;
  GoalNotifier(this._db) : super([]) {
    state = _db.getGoals();
  }

  Future<void> addGoal(GoalModel goal) async {
    await _db.addGoal(goal);
    state = [...state, goal];
  }
}
