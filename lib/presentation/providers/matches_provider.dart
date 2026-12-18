import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../data/repositories/matches_repository.dart';
import '../../data/models/match_model.dart';
import '../../data/models/standing_model.dart';
import '../../core/services/ai_agent_service.dart';

class MatchesProvider with ChangeNotifier {
  final MatchesRepository _repo = MatchesRepository();
  final AiAgentService _agent = AiAgentService();

  List<MatchModel> _liveMatches = [];
  List<MatchModel> _todayMatches = [];
  List<StandingModel> _standings = [];
  bool _isLoading = false;
  String? _error;
  DateTime? _lastUpdated;
  Timer? _autoTimer;

  List<MatchModel> get liveMatches => _liveMatches;
  List<MatchModel> get todayMatches => _todayMatches;
  List<StandingModel> get standings => _standings;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime? get lastUpdated => _lastUpdated;

  MatchesProvider() {
    // Auto refresh live every 45s
    _autoTimer = Timer.periodic(const Duration(seconds: 45), (_) {
      fetchLiveMatches(silent: true);
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchLiveMatches({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }
    try {
      _liveMatches = await _repo.getLiveMatches();
      _lastUpdated = DateTime.now();
      // feed SQL for AI
      unawaited(_agent.autoCollectData());
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTodayMatches() async {
    try {
      _todayMatches = await _repo.getMatchesByDate(DateTime.now());
      _lastUpdated = DateTime.now();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> fetchStandings(int leagueId, {int season = 2024}) async {
    _isLoading = true;
    notifyListeners();
    try {
      _standings = await _repo.getStandings(leagueId, season);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
