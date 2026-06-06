import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserProfile?> getCurrentProfile() async {
    final user = currentUser;
    if (user == null) return null;
    final doc = await _db.collection('users').doc(user.uid).get();
    if (!doc.exists) return null;
    return UserProfile.fromMap(user.uid, doc.data()!);
  }

  Stream<UserProfile?> watchProfile(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserProfile.fromMap(uid, doc.data()!);
    });
  }

  Future<void> signUp({
    required String username,
    required String email,
    required String password,
  }) async {
    UserCredential credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException {
      rethrow;
    }

    final uid = credential.user!.uid;
    try {
      await _db.collection('users').doc(uid).set(
        UserProfile(
          uid: uid,
          username: username.trim(),
          email: email.trim(),
          coins: 100,
        ).toMap(),
      );
    } on FirebaseException {
      await credential.user?.delete();
      rethrow;
    }
  }

  Future<void> login({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> updateDarkMode(String uid, bool isDarkMode) async {
    await _db.collection('users').doc(uid).update({'isDarkMode': isDarkMode});
  }

  Future<bool> purchaseWithCoins(String uid, int price) async {
    final ref = _db.collection('users').doc(uid);
    return _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return false;
      final coins = (snap.data()?['coins'] as num?)?.toInt() ?? 0;
      if (coins < price) return false;
      tx.update(ref, {'coins': coins - price});
      return true;
    });
  }

  Future<void> addCoins(String uid, int amount) async {
    final ref = _db.collection('users').doc(uid);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return;
      final coins = (snap.data()?['coins'] as num?)?.toInt() ?? 0;
      tx.update(ref, {'coins': coins + amount});
    });
  }

  Future<void> recordStudySession(String uid, {int minutes = 5}) async {
    final ref = _db.collection('users').doc(uid);
    final today = DateTime.now();
    final todayKey =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final logRef = ref.collection('study_logs').doc(todayKey);

    await _db.runTransaction((tx) async {
      final userSnap = await tx.get(ref);
      if (!userSnap.exists) return;

      final data = userSnap.data()!;
      final lastStudy = data['lastStudyDate'] != null
          ? DateTime.tryParse(data['lastStudyDate'].toString())
          : null;
      var streak = (data['streak'] as num?)?.toInt() ?? 0;

      if (lastStudy == null) {
        streak = 1;
      } else {
        final diff = today.difference(DateTime(lastStudy.year, lastStudy.month, lastStudy.day)).inDays;
        if (diff == 0) {
          // same day
        } else if (diff == 1) {
          streak += 1;
        } else {
          streak = 1;
        }
      }

      final logSnap = await tx.get(logRef);
      final currentMinutes = (logSnap.data()?['minutes'] as num?)?.toInt() ?? 0;

      tx.set(logRef, {
        'minutes': currentMinutes + minutes,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final level = (data['level'] as num?)?.toInt() ?? 1;
      final newLevel = streak >= 7 && level < 5 ? level + 1 : level;

      tx.update(ref, {
        'streak': streak,
        'lastStudyDate': today.toIso8601String(),
        'level': newLevel,
      });
    });
  }

  Future<Map<String, int>> getStudyLogsLast7Days(String uid) async {
    final now = DateTime.now();
    final result = <String, int>{};
    for (var i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final key =
          '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      result[key] = 0;
    }

    final snap = await _db
        .collection('users')
        .doc(uid)
        .collection('study_logs')
        .get();

    for (final doc in snap.docs) {
      if (result.containsKey(doc.id)) {
        result[doc.id] = (doc.data()['minutes'] as num?)?.toInt() ?? 0;
      }
    }
    return result;
  }

  Future<void> savePurchase(String uid, String bookId) async {
    await _db.collection('users').doc(uid).collection('purchases').doc(bookId).set({
      'purchasedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<Set<String>> getPurchasedBookIds(String uid) async {
    final snap = await _db.collection('users').doc(uid).collection('purchases').get();
    return snap.docs.map((d) => d.id).toSet();
  }
}
