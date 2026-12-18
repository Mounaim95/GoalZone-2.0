import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/app_constants.dart';

/// All sports-provider traffic goes through the GoalZone backend.
/// API provider credentials must never be embedded in the Android APK.
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio _client;

  /// Kept for compatibility with the repository layer.
  bool get hasKey => AppConstants.backendBaseUrl.trim().isNotEmpty;

  ApiService._internal() {
    _client = Dio(BaseOptions(
      baseUrl: AppConstants.backendBaseUrl,
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 18),
      sendTimeout: const Duration(seconds: 12),
      responseType: ResponseType.json,
      headers: const {'Accept': 'application/json'},
    ));

    if (kDebugMode) {
      _client.interceptors.add(LogInterceptor(
        requestHeader: false,
        requestBody: false,
        responseHeader: false,
        responseBody: false,
        error: true,
      ));
    }
  }

  Future<Response<dynamic>> _get(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) {
    return _client.get<dynamic>(
      path,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
    );
  }

  Future<Response<dynamic>> getLiveMatches({int? leagueId}) =>
      _get('/fixtures', queryParameters: {
        'live': 'all',
        if (leagueId != null) 'league': leagueId,
      });

  Future<Response<dynamic>> getFixturesByDate(String date, {int? leagueId}) =>
      _get('/fixtures', queryParameters: {
        'date': date,
        if (leagueId != null) 'league': leagueId,
      });

  Future<Response<dynamic>> getStandings(int leagueId, int season) =>
      _get('/standings', queryParameters: {
        'league': leagueId,
        'season': season,
      });

  Future<Response<dynamic>> getMatchStatistics(int fixtureId) =>
      _get('/fixtures/statistics', queryParameters: {'fixture': fixtureId});

  Future<Response<dynamic>> getMatchEvents(int fixtureId) =>
      _get('/fixtures/events', queryParameters: {'fixture': fixtureId});

  Future<Response<dynamic>> getMatchLineups(int fixtureId) =>
      _get('/fixtures/lineups', queryParameters: {'fixture': fixtureId});

  Future<Response<dynamic>> getHeadToHead(int team1Id, int team2Id) =>
      _get('/fixtures/headtohead', queryParameters: {
        'h2h': '$team1Id-$team2Id',
      });

  Future<Response<dynamic>> getTopScorers(int leagueId, int season) =>
      _get('/players/topscorers', queryParameters: {
        'league': leagueId,
        'season': season,
      });

  Future<Response<dynamic>> searchTeams(String query) =>
      _get('/teams', queryParameters: {'search': query});

  Future<Response<dynamic>> getLeagues({String? country}) =>
      _get('/leagues', queryParameters: {
        if (country != null) 'country': country,
        'current': true,
      });
}
