import 'package:flutter/foundation.dart';
import '../../data/repositories/user_repository.dart';

class FavoritesProvider with ChangeNotifier {
  final UserRepository _repo = UserRepository();

  Set<String> _favoriteMatches = {};
  Set<String> _favoriteTeams = {};
  Set<String> _favoriteLeagues = {};
  String? _uid;

  Set<String> get favoriteMatches => _favoriteMatches;
  Set<String> get favoriteTeams => _favoriteTeams;
  Set<String> get favoriteLeagues => _favoriteLeagues;

  void loadFromUser({
    required String uid,
    required List<String> matches,
    required List<String> teams,
    required List<String> leagues,
  }) {
    _uid = uid;
    _favoriteMatches = matches.toSet();
    _favoriteTeams = teams.toSet();
    _favoriteLeagues = leagues.toSet();
    notifyListeners();
  }

  bool isMatchFavorite(String matchId) => _favoriteMatches.contains(matchId);
  bool isTeamFavorite(String teamId) => _favoriteTeams.contains(teamId);
  bool isLeagueFavorite(String leagueId) => _favoriteLeagues.contains(leagueId);

  Future<void> toggleMatchFavorite(String matchId) async {
    if (_uid == null) return;

    if (_favoriteMatches.contains(matchId)) {
      _favoriteMatches.remove(matchId);
    } else {
      _favoriteMatches.add(matchId);
    }
    notifyListeners();

    await _repo.toggleFavoriteMatch(_uid!, matchId);
  }

  Future<void> toggleTeamFavorite(String teamId) async {
    if (_uid == null) return;

    if (_favoriteTeams.contains(teamId)) {
      _favoriteTeams.remove(teamId);
    } else {
      _favoriteTeams.add(teamId);
    }
    notifyListeners();

    await _repo.toggleFavoriteTeam(_uid!, teamId);
  }

  Future<void> toggleLeagueFavorite(String leagueId) async {
    if (_uid == null) return;

    if (_favoriteLeagues.contains(leagueId)) {
      _favoriteLeagues.remove(leagueId);
    } else {
      _favoriteLeagues.add(leagueId);
    }
    notifyListeners();

    await _repo.toggleFavoriteLeague(_uid!, leagueId);
  }
}
