import 'package:flutter/material.dart';
import '../models/focus_session_model.dart';
import '../services/database_service.dart';
import '../services/preferences_service.dart';

class FocusProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final PreferencesService _prefs = PreferencesService();

  List<FocusSession> _sessions = [];
  bool _isLoading = false;

  List<FocusSession> get sessions => _sessions;
  bool get isLoading => _isLoading;

  int get todayMinutes {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    int total = 0;
    for (final session in _sessions) {
      if (session.createdAt.isAfter(todayStart)) {
        total += session.durationSeconds ~/ 60;
      }
    }
    return total;
  }

  int get weekMinutes {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekStartDate = DateTime(weekStart.year, weekStart.month, weekStart.day);

    int total = 0;
    for (final session in _sessions) {
      if (session.createdAt.isAfter(weekStartDate)) {
        total += session.durationSeconds ~/ 60;
      }
    }
    return total;
  }

  Future<void> loadSessions() async {
    _isLoading = true;
    notifyListeners();

    _sessions = await _db.getFocusSessions();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addSession(FocusSession session) async {
    final id = await _db.insertFocusSession(session);
    _sessions.add(
      FocusSession(
        id: id,
        name: session.name,
        durationSeconds: session.durationSeconds,
        createdAt: session.createdAt,
      ),
    );
    notifyListeners();
  }

  Future<void> addSessionByMinutes(int minutes) async {
    final session = FocusSession(
      name: 'Focus Session',
      durationSeconds: minutes * 60,
      createdAt: DateTime.now(),
    );
    await addSession(session);
  }

  Future<void> deleteSession(int id) async {
    await _db.deleteFocusSession(id);
    _sessions.removeWhere((session) => session.id == id);
    notifyListeners();
  }

  Future<void> recordCompletedSession(int durationSeconds) async {
    await _prefs.addFocusTime(durationSeconds);
    notifyListeners();
  }
}
