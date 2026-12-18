class AppConstants {
  static const String appName = 'GoalZone';
  static const String appVersion = '2.0.0';

  /// Backend URL. For a backend running in Termux on the same Android phone,
  /// 127.0.0.1 is correct. For production, pass an HTTPS URL at build time.
  static const String backendBaseUrl = String.fromEnvironment(
    'GOALZONE_BACKEND_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static const List<Map<String, dynamic>> supportedSports = [
    {'id': 'football', 'name': 'كرة القدم', 'icon': '⚽'},
    {'id': 'basketball', 'name': 'كرة السلة', 'icon': '🏀'},
    {'id': 'formula1', 'name': 'فورمولا 1', 'icon': '🏎️'},
  ];

  static const Map<int, Map<String, String>> popularLeagues = {
    39: {'name': 'Premier League', 'country': 'England'},
    140: {'name': 'La Liga', 'country': 'Spain'},
    135: {'name': 'Serie A', 'country': 'Italy'},
    78: {'name': 'Bundesliga', 'country': 'Germany'},
    61: {'name': 'Ligue 1', 'country': 'France'},
    2: {'name': 'Champions League', 'country': 'World'},
    3: {'name': 'Europa League', 'country': 'World'},
    200: {'name': 'Botola Pro', 'country': 'Morocco'},
    307: {'name': 'Saudi Pro League', 'country': 'Saudi Arabia'},
  };

  static const Duration liveMatchesCache = Duration(seconds: 20);
  static const Duration fixturesCache = Duration(minutes: 3);
  static const Duration standingsCache = Duration(minutes: 10);
  static const Duration newsCache = Duration(minutes: 10);
  static const int defaultPageSize = 20;

  static const String sampleAudio1 =
      'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';
  static const String sampleAudio2 =
      'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3';
  static const String sampleAudio3 =
      'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3';
}
