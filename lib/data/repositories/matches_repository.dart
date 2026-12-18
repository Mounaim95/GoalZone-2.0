import 'package:dio/dio.dart';
import '../../core/services/api_service.dart';
import '../../core/services/cache_service.dart';
import '../../core/constants/app_constants.dart';
import '../models/match_model.dart';
import '../models/standing_model.dart';
import '../datasources/mock_data.dart';

class MatchesRepository {
  final ApiService _api = ApiService();
  final CacheService _cache = CacheService();

  List<MatchModel> _parseMatches(dynamic raw) {
    if (raw is! List) return <MatchModel>[];
    return raw
        .whereType<Map>()
        .map((row) => MatchModel.fromApi(Map<String, dynamic>.from(row)))
        .toList();
  }

  dynamic _responseList(Response<dynamic> response) {
    final body = response.data;
    if (body is! Map) {
      throw const FormatException('Invalid sports API response');
    }
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) {
      throw StateError('Sports provider returned an API error');
    }
    return body['response'] ?? <dynamic>[];
  }

  Future<List<MatchModel>> _loadMatches({
    required String cacheKey,
    required Duration ttl,
    required Future<Response<dynamic>> Function() request,
    required List<Map<String, dynamic>> demo,
  }) async {
    final fresh = _cache.get(cacheKey);
    if (fresh is List) {
      try {
        return _parseMatches(fresh);
      } catch (_) {
        // Ignore malformed cache and request fresh data.
      }
    }

    try {
      final raw = _responseList(await request());
      final list = raw is List ? raw : <dynamic>[];
      await _cache.set(cacheKey, list, expiry: ttl);
      return _parseMatches(list);
    } catch (_) {
      // A stale cache is more useful than fabricated live scores.
      final stale = _cache.getStale(cacheKey);
      if (stale is List) {
        try {
          return _parseMatches(stale);
        } catch (_) {}
      }
      return _parseMatches(demo);
    }
  }

  Future<List<MatchModel>> getLiveMatches() => _loadMatches(
        cacheKey: 'live_matches',
        ttl: AppConstants.liveMatchesCache,
        request: () => _api.getLiveMatches(),
        demo: MockData.liveMatches,
      );

  Future<List<MatchModel>> getMatchesByDate(DateTime date) {
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return _loadMatches(
      cacheKey: 'fixtures_$dateStr',
      ttl: AppConstants.fixturesCache,
      request: () => _api.getFixturesByDate(dateStr),
      demo: MockData.todayMatches,
    );
  }

  Future<List<StandingModel>> getStandings(int leagueId, int season) async {
    final cacheKey = 'standings_${leagueId}_$season';
    final cached = _cache.get(cacheKey);
    if (cached is List) {
      try {
        return cached
            .whereType<Map>()
            .map((e) => StandingModel.fromApi(Map<String, dynamic>.from(e)))
            .toList();
      } catch (_) {}
    }
    try {
      final raw = _responseList(await _api.getStandings(leagueId, season));
      if (raw is! List || raw.isEmpty) return <StandingModel>[];
      final league = raw.first is Map ? raw.first['league'] : null;
      final groups = league is Map ? league['standings'] : null;
      final rows = groups is List && groups.isNotEmpty ? groups.first : null;
      if (rows is! List) return <StandingModel>[];
      await _cache.set(cacheKey, rows, expiry: AppConstants.standingsCache);
      return rows.whereType<Map>()
          .map((e) => StandingModel.fromApi(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return MockData.standings
          .map((e) => StandingModel.fromApi(e))
          .toList();
    }
  }

  Future<List<Map<String, dynamic>>> getMatchEvents(int fixtureId) async {
    try {
      final raw = _responseList(await _api.getMatchEvents(fixtureId));
      if (raw is! List) return <Map<String, dynamic>>[];
      return raw.whereType<Map>().map((row) {
        final map = Map<String, dynamic>.from(row);
        final time = map['time'] is Map ? map['time'] as Map : const {};
        final team = map['team'] is Map ? map['team'] as Map : const {};
        final player = map['player'] is Map ? map['player'] as Map : const {};
        return <String, dynamic>{
          'time': time['elapsed'],
          'type': map['type'],
          'team': team['name'],
          'player': player['name'],
          'detail': map['detail'] ?? '',
        };
      }).toList();
    } catch (_) {
      return MockData.eventsFor(fixtureId.toString());
    }
  }

  Future<Map<String, dynamic>?> getMatchStatistics(int fixtureId) async {
    try {
      final raw = _responseList(await _api.getMatchStatistics(fixtureId));
      return {'statistics': raw};
    } catch (_) {
      return null;
    }
  }
}
