import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_model.dart';
import '../models/news_model.dart';

class FirestoreService {
  FirebaseFirestore get _db {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not configured. Run flutterfire configure first.');
    }
    return FirebaseFirestore.instance;
  }

  // ==================== USERS ====================

  Future<void> createUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!, uid);
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
  }

  Future<void> updateLastLogin(String uid) async {
    await _db.collection('users').doc(uid).update({
      'lastLogin': FieldValue.serverTimestamp(),
    });
  }

  // ==================== FAVORITES ====================

  Future<void> toggleFavoriteTeam(String uid, String teamId) async {
    final doc = await _db.collection('users').doc(uid).get();
    final teams = List<String>.from(doc.data()?['favoriteTeams'] ?? []);

    if (teams.contains(teamId)) {
      teams.remove(teamId);
    } else {
      teams.add(teamId);
    }

    await _db.collection('users').doc(uid).update({
      'favoriteTeams': teams,
    });
  }

  Future<void> toggleFavoriteLeague(String uid, String leagueId) async {
    final doc = await _db.collection('users').doc(uid).get();
    final leagues = List<String>.from(doc.data()?['favoriteLeagues'] ?? []);

    if (leagues.contains(leagueId)) {
      leagues.remove(leagueId);
    } else {
      leagues.add(leagueId);
    }

    await _db.collection('users').doc(uid).update({
      'favoriteLeagues': leagues,
    });
  }

  Future<void> toggleFavoriteMatch(String uid, String matchId) async {
    final doc = await _db.collection('users').doc(uid).get();
    final matches = List<String>.from(doc.data()?['favoriteMatches'] ?? []);

    if (matches.contains(matchId)) {
      matches.remove(matchId);
    } else {
      matches.add(matchId);
    }

    await _db.collection('users').doc(uid).update({
      'favoriteMatches': matches,
    });
  }

  // ==================== NEWS ====================

  Stream<List<NewsModel>> getNewsStream({String? category, int limit = 20}) {
    Query query = _db
        .collection('news')
        .orderBy('publishedAt', descending: true)
        .limit(limit);

    if (category != null && category != 'الكل') {
      query = query.where('category', isEqualTo: category);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => NewsModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  Future<void> addNews(NewsModel news) async {
    await _db.collection('news').add(news.toMap());
  }

  // ==================== NOTIFICATIONS TOKENS ====================

  Future<void> saveFcmToken(String uid, String token) async {
    await _db.collection('users').doc(uid).update({
      'fcmTokens': FieldValue.arrayUnion([token]),
    });
  }

  Future<void> removeFcmToken(String uid, String token) async {
    await _db.collection('users').doc(uid).update({
      'fcmTokens': FieldValue.arrayRemove([token]),
    });
  }
}
