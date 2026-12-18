import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/services/notification_service.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/matches_provider.dart';
import 'presentation/providers/favorites_provider.dart';

class GoalZoneApp extends StatefulWidget {
  const GoalZoneApp({super.key});

  @override
  State<GoalZoneApp> createState() => _GoalZoneAppState();
}

class _GoalZoneAppState extends State<GoalZoneApp> {
  @override
  void initState() {
    super.initState();
    NotificationService().initialize();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MatchesProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ],
      child: MaterialApp(
        title: 'GoalZone',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
