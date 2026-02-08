import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import '../models/focus_session_model.dart';
import 'auth_service.dart';

class CloudSyncService extends ChangeNotifier {
  static final CloudSyncService _instance = CloudSyncService._internal();
  factory CloudSyncService() => _instance;
  CloudSyncService._internal();

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  bool _isSyncing = false;
  DateTime? _lastSyncTime;
  String? _error;

  bool get isSyncing => _isSyncing;
  DateTime? get lastSyncTime => _lastSyncTime;
  String? get error => _error;
  bool get canSync => _authService.isLoggedIn;

  String? get _userId => _authService.user?.uid;

  CollectionReference<Map<String, dynamic>>? get _tasksCollection {
    if (_userId == null) return null;
    return _firestore.collection('users').doc(_userId).collection('tasks');
  }

  CollectionReference<Map<String, dynamic>>? get _sessionsCollection {
    if (_userId == null) return null;
    return _firestore.collection('users').doc(_userId).collection('focus_sessions');
  }

  Future<bool> syncTasks(List<Task> tasks) async {
    if (!canSync || _tasksCollection == null) {
      _error = 'Please sign in to sync your data';
      notifyListeners();
      return false;
    }

    try {
      _isSyncing = true;
      _error = null;
      notifyListeners();

      WriteBatch batch = _firestore.batch();

      for (final task in tasks) {
        final docId = task.id?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString();
        final docRef = _tasksCollection!.doc(docId);
        batch.set(docRef, {
          'id': task.id,
          'title': task.title,
          'description': task.description,
          'dueAt': task.dueAt?.toIso8601String(),
          'isFinished': task.isFinished,
          'isImportant': task.isImportant,
          'category': task.category.index,
          'priority': task.priority.index,
          'createdAt': task.createdAt.toIso8601String(),
          'updatedAt': FieldValue.serverTimestamp(),
          'syncedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      await batch.commit();

      _lastSyncTime = DateTime.now();
      _isSyncing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to sync tasks: ${e.toString()}';
      _isSyncing = false;
      notifyListeners();
      return false;
    }
  }

  Future<List<Task>> fetchTasks() async {
    if (!canSync || _tasksCollection == null) {
      return [];
    }

    try {
      _isSyncing = true;
      _error = null;
      notifyListeners();

      final snapshot = await _tasksCollection!.get();

      final tasks = snapshot.docs.map((doc) {
        final data = doc.data();
        return Task(
          id: data['id'],
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          dueAt: data['dueAt'] != null ? DateTime.parse(data['dueAt']) : null,
          isFinished: data['isFinished'] ?? false,
          isImportant: data['isImportant'] ?? false,
          category: TaskCategory.values[data['category'] ?? 4],
          priority: TaskPriority.values[data['priority'] ?? 1],
          createdAt: data['createdAt'] != null
              ? DateTime.parse(data['createdAt'])
              : DateTime.now(),
        );
      }).toList();

      _lastSyncTime = DateTime.now();
      _isSyncing = false;
      notifyListeners();
      return tasks;
    } catch (e) {
      _error = 'Failed to fetch tasks: ${e.toString()}';
      _isSyncing = false;
      notifyListeners();
      return [];
    }
  }

  Future<bool> uploadTask(Task task) async {
    if (!canSync || _tasksCollection == null) return false;

    try {
      final docId = task.id?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString();
      await _tasksCollection!.doc(docId).set({
        'id': task.id,
        'title': task.title,
        'description': task.description,
        'dueAt': task.dueAt?.toIso8601String(),
        'isFinished': task.isFinished,
        'isImportant': task.isImportant,
        'category': task.category.index,
        'priority': task.priority.index,
        'createdAt': task.createdAt.toIso8601String(),
        'updatedAt': FieldValue.serverTimestamp(),
        'syncedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return true;
    } catch (e) {
      _error = 'Failed to upload task: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTask(String taskId) async{
    if (!canSync || _tasksCollection == null) return false;

    try {
      await _tasksCollection!.doc(taskId).delete();
      return true;
    } catch (e) {
      _error = 'Failed to delete task: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<bool> syncFocusSessions(List<FocusSession> sessions) async {
    if (!canSync || _sessionsCollection == null) {
      _error = 'Please sign in to sync your data';
      notifyListeners();
      return false;
    }

    try {
      _isSyncing = true;
      _error = null;
      notifyListeners();

      WriteBatch batch = _firestore.batch();

      for (final session in sessions) {
        final docId = session.id?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString();
        final docRef = _sessionsCollection!.doc(docId);
        batch.set(docRef, {
          'id': session.id,
          'name': session.name,
          'durationSeconds': session.durationSeconds,
          'createdAt': session.createdAt.toIso8601String(),
          'syncedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      await batch.commit();

      _lastSyncTime = DateTime.now();
      _isSyncing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to sync sessions: ${e.toString()}';
      _isSyncing = false;
      notifyListeners();
      return false;
    }
  }

  Future<List<FocusSession>> fetchFocusSessions() async {
    if (!canSync || _sessionsCollection == null) {
      return [];
    }

    try {
      _isSyncing = true;
      _error = null;
      notifyListeners();

      final snapshot = await _sessionsCollection!.get();

      final sessions = snapshot.docs.map((doc) {
        final data = doc.data();
        return FocusSession(
          id: data['id'],
          name: data['name'] ?? 'Focus Session',
          durationSeconds: data['durationSeconds'] ?? 0,
          createdAt: data['createdAt'] != null
              ? DateTime.parse(data['createdAt'])
              : DateTime.now(),
        );
      }).toList();

      _lastSyncTime = DateTime.now();
      _isSyncing = false;
      notifyListeners();
      return sessions;
    } catch (e) {
      _error = 'Failed to fetch sessions: ${e.toString()}';
      _isSyncing = false;
      notifyListeners();
      return [];
    }
  }

  Future<bool> uploadFocusSession(FocusSession session) async {
    if (!canSync || _sessionsCollection == null) return false;

    try {
      final docId = session.id?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString();
      await _sessionsCollection!.doc(docId).set({
        'id': session.id,
        'name': session.name,
        'durationSeconds': session.durationSeconds,
        'createdAt': session.createdAt.toIso8601String(),
        'syncedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return true;
    } catch (e) {
      _error = 'Failed to upload session: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<bool> syncSettings(Map<String, dynamic> settings) async {
    if (!canSync || _userId == null) return false;

    try {
      await _firestore.collection('users').doc(_userId).update({
        'settings': settings,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      _error = 'Failed to sync settings: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchSettings() async {
    if (!canSync || _userId == null) return null;

    try {
      final doc = await _firestore.collection('users').doc(_userId).get();
      if (doc.exists) {
        return doc.data()?['settings'] as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      _error = 'Failed to fetch settings: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  Future<bool> syncAll() async {
    if (!canSync) {
      _error = 'Please sign in to sync your data';
      notifyListeners();
      return false;
    }

    try {
      _isSyncing = true;
      _error = null;
      notifyListeners();

      _lastSyncTime = DateTime.now();
      _isSyncing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Sync failed: ${e.toString()}';
      _isSyncing = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Stream<List<Task>> watchTasks() {
    if (!canSync || _tasksCollection == null) {
      return Stream.value([]);
    }

    return _tasksCollection!.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Task(
          id: data['id'],
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          dueAt: data['dueAt'] != null ? DateTime.parse(data['dueAt']) : null,
          isFinished: data['isFinished'] ?? false,
          isImportant: data['isImportant'] ?? false,
          category: TaskCategory.values[data['category'] ?? 4],
          priority: TaskPriority.values[data['priority'] ?? 1],
          createdAt: data['createdAt'] != null
              ? DateTime.parse(data['createdAt'])
              : DateTime.now(),
        );
      }).toList();
    });
  }
}
