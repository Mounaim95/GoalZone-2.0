import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../data/models/match_model.dart';
import '../../data/repositories/matches_repository.dart';

/// Polls live fixtures and fires local notifications when score changes (goals).
class GoalWatcherService {
  static final GoalWatcherService _instance = GoalWatcherService._internal();
  factory GoalWatcherService() => _instance;
  GoalWatcherService._internal();

  final MatchesRepository _repo = MatchesRepository();
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  final Map<String, String> _lastScore = {};
  Timer? _timer;
  bool _ready = false;
  bool enabled = true;

  Future<void> init() async {
    if (_ready) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _notifications.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    _ready = true;
  }

  void start({Duration interval = const Duration(seconds: 30)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => tick());
    // first tick soon
    Future.delayed(const Duration(seconds: 3), tick);
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> tick() async {
    if (!enabled) return;
    try {
      await init();
      final live = await _repo.getLiveMatches();
      for (final m in live) {
        await _checkGoal(m);
      }
    } catch (_) {}
  }

  Future<void> _checkGoal(MatchModel m) async {
    final key = m.id;
    final score = '${m.homeScore ?? 0}-${m.awayScore ?? 0}';
    final prev = _lastScore[key];
    if (prev == null) {
      _lastScore[key] = score;
      return;
    }
    if (prev != score) {
      _lastScore[key] = score;
      final title = '⚽ هدف!';
      final body =
          '${m.homeTeam} $score ${m.awayTeam}\n${m.league}${m.minute != null ? " — ${m.minute}'" : ""}';
      await _show(title, body, id: key.hashCode);
    }
  }

  Future<void> _show(String title, String body, {required int id}) async {
    const android = AndroidNotificationDetails(
      'goalzone_goals',
      'أهداف مباشرة',
      channelDescription: 'إشعارات الأهداف في المباريات المباشرة',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );
    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
    );
    await _notifications.show(
      id,
      title,
      body,
      const NotificationDetails(android: android, iOS: ios),
    );
  }

  /// Demo: fire a sample goal notification (for testing without live API)
  Future<void> demoGoalNotification() async {
    await init();
    await _show(
      '⚽ هدف! (تجريبي)',
      'Manchester City 2-1 Liverpool\nPremier League — 72\'',
      id: 99901,
    );
  }
}
