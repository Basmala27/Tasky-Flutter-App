import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static final PreferencesService _instance = PreferencesService._internal();
  factory PreferencesService() => _instance;
  PreferencesService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> incrementTasksCompleted() async {
    final count = getTasksCompleted();
    await _prefs?.setInt('tasks_completed', count + 1);
  }

  int getTasksCompleted() {
    return _prefs?.getInt('tasks_completed') ?? 0;
  }

  Future<void> addFocusTime(int seconds) async {
    final total = getTotalFocusTime();
    await _prefs?.setInt('total_focus_time', total + seconds);
  }

  int getTotalFocusTime() {
    return _prefs?.getInt('total_focus_time') ?? 0;
  }

  Future<void> updateStreak(bool taskCompletedToday) async {
    final lastDate = _prefs?.getString('last_task_date');
    final today = DateTime.now().toIso8601String().split('T')[0];

    if (taskCompletedToday) {
      if (lastDate == null) {
        await _prefs?.setInt('current_streak', 1);
      } else if (lastDate != today) {
        final yesterday = DateTime.now()
            .subtract(const Duration(days: 1))
            .toIso8601String()
            .split('T')[0];

        if (lastDate == yesterday) {
          final streak = getCurrentStreak();
          await _prefs?.setInt('current_streak', streak + 1);
        } else {
          await _prefs?.setInt('current_streak', 1);
        }
      }
      await _prefs?.setString('last_task_date', today);
    }
  }

  int getCurrentStreak() {
    return _prefs?.getInt('current_streak') ?? 0;
  }

  Future<void> setDarkMode(bool isDark) async {
    await _prefs?.setBool('dark_mode', isDark);
  }

  bool isDarkMode() {
    return _prefs?.getBool('dark_mode') ?? false;
  }

  Future<void> setDefaultTimerDuration(int seconds) async {
    await _prefs?.setInt('default_timer', seconds);
  }

  int getDefaultTimerDuration() {
    return _prefs?.getInt('default_timer') ?? 1500;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _prefs?.setBool('notifications_enabled', enabled);
  }

  Future<bool> getNotificationsEnabled() async {
    return _prefs?.getBool('notifications_enabled') ?? true;
  }

  Future<void> setBiometricsEnabled(bool enabled) async {
    await _prefs?.setBool('biometrics_enabled', enabled);
  }

  Future<bool> getBiometricsEnabled() async {
    return _prefs?.getBool('biometrics_enabled') ?? false;
  }

  Future<int> getTotalFocusMinutes() async {
    final seconds = getTotalFocusTime();
    return (seconds / 60).round();
  }
}
