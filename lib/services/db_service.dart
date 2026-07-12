import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ── Firestore helpers
class DbService {
  static FirebaseFirestore get db => FirebaseFirestore.instance;
  static String get uid => FirebaseAuth.instance.currentUser!.uid;

  static DocumentReference get _userDoc => db.collection('users').doc(uid);

  // ── prefs
  static Future<void> savePrefs(Map<String, dynamic> data) =>
      _userDoc.set({'prefs': data}, SetOptions(merge: true));

  static Future<Map<String, dynamic>> loadPrefs() async {
    final snap = await _userDoc.get();
    if (!snap.exists) return {};
    final d = snap.data() as Map<String, dynamic>?;
    return (d?['prefs'] as Map<String, dynamic>?) ?? {};
  }

  // ── tasks
  static CollectionReference get _tasks => _userDoc.collection('tasks');

  static Future<void> saveTask(Map<String, dynamic> data) =>
      _tasks.doc(data['id'] as String).set(data);

  static Future<void> deleteTask(String id) => _tasks.doc(id).delete();

  static Future<List<Map<String, dynamic>>> loadTasks() async {
    final snap = await _tasks.get();
    return snap.docs.map((d) => d.data() as Map<String, dynamic>).toList();
  }

  // ── study subjects
  static CollectionReference get _studySubjects => _userDoc.collection('study_subjects');

  static Future<void> saveStudySubject(Map<String, dynamic> data) =>
      _studySubjects.doc(data['name'] as String).set(data);

  static Future<void> deleteStudySubject(String name) => _studySubjects.doc(name).delete();

  static Future<List<Map<String, dynamic>>> loadStudySubjects() async {
    final snap = await _studySubjects.get();
    return snap.docs.map((d) => d.data() as Map<String, dynamic>).toList();
  }

  // ── syllabus subjects
  static CollectionReference get _syllabusSubjects => _userDoc.collection('syllabus_subjects');

  static Future<void> saveSyllabusSubject(String id, Map<String, dynamic> data) =>
      _syllabusSubjects.doc(id).set(data);

  static Future<void> deleteSyllabusSubject(String id) => _syllabusSubjects.doc(id).delete();

  static Future<List<Map<String, dynamic>>> loadSyllabusSubjects() async {
    final snap = await _syllabusSubjects.get();
    return snap.docs.map((d) => d.data() as Map<String, dynamic>).toList();
  }

  // ── calendar events
  static CollectionReference get _calendarEvents => _userDoc.collection('calendar_events');

  static Future<void> saveCalendarEvent(String key, Map<String, dynamic> data) =>
      _calendarEvents.doc(key).set(data);

  static Future<void> deleteCalendarEvent(String key) => _calendarEvents.doc(key).delete();

  static Future<List<Map<String, dynamic>>> loadCalendarEvents() async {
    final snap = await _calendarEvents.get();
    return snap.docs.map((d) => d.data() as Map<String, dynamic>).toList();
  }
}
