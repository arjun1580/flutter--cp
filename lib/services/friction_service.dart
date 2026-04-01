import 'package:flutter/material.dart';
import '../widgets/friction_overlay.dart';
import 'local_db_service.dart';
import 'punishment_manager.dart';

class FrictionService {
  final LocalDbService _db;
  final PunishmentManager _punishmentManager;

  FrictionService(this._db, this._punishmentManager);

  Future<void> checkAndShowFriction(String packageName) async {
    final profile = _db.getProfile();
    if (profile == null) return;
    
    if (profile.monitoredApps.contains(packageName)) {
      // Logic handled in UsageTrackerService
    }
  }

  void showOverlay(BuildContext context, String appName, int level) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => FrictionOverlay(
        frictionLevel: level,
        appName: appName,
        onCancel: () {
          Navigator.pop(context);
        },
        onContinue: () {
          Navigator.pop(context);
          _punishmentManager.applyPunishment(appName);
        },
      ),
    );
  }
}
