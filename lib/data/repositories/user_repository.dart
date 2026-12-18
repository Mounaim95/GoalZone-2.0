import '../datasources/firestore_service.dart';
import '../models/user_model.dart';

class UserRepository {
  final FirestoreService _firestore = FirestoreService();

  Future<UserModel?> getUser(String uid) => _firestore.getUser(uid);

  Future<void> updateProfile(String uid, {String? name, String? photoUrl}) {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (photoUrl != null) data['photoUrl'] = photoUrl;
    return _firestore.updateUser(uid, data);
  }

  Future<void> toggleFavoriteTeam(String uid, String teamId) =>
      _firestore.toggleFavoriteTeam(uid, teamId);

  Future<void> toggleFavoriteLeague(String uid, String leagueId) =>
      _firestore.toggleFavoriteLeague(uid, leagueId);

  Future<void> toggleFavoriteMatch(String uid, String matchId) =>
      _firestore.toggleFavoriteMatch(uid, matchId);

  Future<void> updateNotificationSettings(
      String uid, Map<String, bool> settings) {
    return _firestore.updateUser(uid, {'notificationSettings': settings});
  }

  Future<void> saveFcmToken(String uid, String token) =>
      _firestore.saveFcmToken(uid, token);
}
