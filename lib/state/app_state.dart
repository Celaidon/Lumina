import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';
import '../services/db_service.dart';

// ─── APP STATE (profile, theme) ─────────────────────────────────────────────

class AppState extends ChangeNotifier {
  AppState._();
  static final instance = AppState._();

  String userEmail = '';
  Uint8List? profileBytes;  // local bytes for display; no remote storage on free plan
  bool darkMode = false;

  void setEmail(String e) { userEmail = e; notifyListeners(); }
  void setProfile(Uint8List? b) { profileBytes = b; notifyListeners(); }

  void toggleDark() {
    darkMode = !darkMode;
    notifyListeners();
    // Persist to Firestore (fire-and-forget)
    if (userEmail.isNotEmpty) {
      DbService.savePrefs({'darkMode': darkMode}).catchError((_) {});
    }
  }

  Future<void> loadPrefs() async {
    try {
      final prefs = await DbService.loadPrefs();
      darkMode = (prefs['darkMode'] as bool?) ?? false;
      notifyListeners();
    } catch (_) {}
  }

  void logout() {
    userEmail    = '';
    profileBytes = null;
    darkMode     = false;
    notifyListeners();
    AuthService.instance.logout();
  }
}
