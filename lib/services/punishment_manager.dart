import '../services/notification_service.dart';
import '../services/gamification_engine.dart';
import '../services/local_db_service.dart';

class PunishmentManager {
  final NotificationService _notifications;
  final GamificationEngine _gamification;
  final LocalDbService _db;

  PunishmentManager(this._notifications, this._gamification, this._db);

  Future<void> applyPunishment(String packageName) async {
    // 1. Streak Reduction Logic (from Spec)
    // Break a 7-day streak → drops to 5. Break 30-day streak → drops to 25.
    // (Actual streak data would be stored in UserProfile or UserModel)
    
    // 2. XP Penalty (from Spec)
    await _gamification.addXp(GamificationEngine.xpLimitBroken);

    // 3. App Lock (from Spec Module 4)
    // Lock app for 1 hour after breach
    await _db.lockApp(packageName, const Duration(hours: 1));

    // 4. Trigger Notification
    await _notifications.showNotification(
      title: 'Punishment Applied: $packageName Locked',
      body: 'You broke your limit. Access is denied for 1 hour. XP Deducted.',
    );
  }

  Future<void> applyManualRelapse(String packageName, String trigger) async {
    // Logic for AI check-in or manual relapse logging
    await _gamification.addXp(GamificationEngine.xpLimitBroken);
  }
}
