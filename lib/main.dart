import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app.dart';
import 'firebase/firebase_options.dart';
import 'core/services/cache_service.dart';
import 'core/services/i18n.dart';
import 'core/services/goal_watcher_service.dart';
import 'core/services/ai_agent_service.dart';
import 'data/local/sql_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  await Hive.initFlutter();
  await CacheService().init();
  await I18n.load('ar');
  await SqlDatabase.instance;

  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    debugPrint('Firebase not configured: $e');
  }

  // Live goal notifications (poll API / mock scores)
  final goals = GoalWatcherService();
  await goals.init();
  goals.start(interval: const Duration(seconds: 30));

  AiAgentService().autoCollectData();

  runApp(const GoalZoneApp());
}
