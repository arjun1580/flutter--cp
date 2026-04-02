import '../services/local_db_service.dart';

class GamificationEngine {
  final LocalDbService _db;

  GamificationEngine(this._db);

  // XP Constants from Spec
  static const int xpDayClean = 100;
  static const int xpFrictionRespected = 50;
  static const int xpAiSuggestionCompleted = 30;
  static const int xpCheckInCompleted = 20;
  static const int xpPenaltyTaskCompleted = 25;
  
  static const int xpLimitBroken = -75;
  static const int xpAiInterventionDismissed = -50;

  Future<void> addXp(int amount) async {
    final user = _db.getUser();
    if (user == null) return;

    user.xp += amount;
    if (user.xp < 0) user.xp = 0;

    // Levels tied to self-control milestones:
    // Level 1 (0–500 XP): "Aware"
    // Level 2 (500–1500 XP): "Resisting"
    // Level 3 (1500–3500 XP): "Disciplined"
    // Level 4 (3500–7000 XP): "Focused"
    // Level 5 (7000+ XP): "Mind Over Dopamine"
    
    int newLevel = _calculateLevel(user.xp);
    if (newLevel > user.level) {
      user.level = newLevel;
    }

    await _db.saveUser(user);
  }

  int _calculateLevel(int xp) {
    if (xp < 500) return 1;
    if (xp < 1500) return 2;
    if (xp < 3500) return 3;
    if (xp < 7000) return 4;
    return 5;
  }

  String getLevelTitle(int level) {
    switch (level) {
      case 1: return "Aware";
      case 2: return "Resisting";
      case 3: return "Disciplined";
      case 4: return "Focused";
      case 5: return "Mind Over Dopamine";
      default: return "Novice";
    }
  }

  // Check if a feature is unlocked
  bool isFeatureUnlocked(String feature, int level) {
    switch (feature) {
      case 'themes': return level >= 1;
      case 'relapse_analysis': return level >= 2;
      case 'hardcore_mode': return level >= 3;
      case 'ai_persona': return level >= 4;
      case 'ghost_mode': return level >= 5;
      default: return false;
    }
  }
}
