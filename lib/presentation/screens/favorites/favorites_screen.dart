import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorites_provider.dart';
import '../auth/login_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final favs = context.watch<FavoritesProvider>();

    if (!auth.isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text('المفضلة')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.favorite_border, size: 64, color: AppTheme.primaryColor.withOpacity(0.5)),
                const SizedBox(height: 16),
                Text('سجّل دخولك لحفظ المفضلة', style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                  child: const Text('تسجيل الدخول'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Sync favorites from user model once
    final user = auth.user;
    if (user != null) {
      favs.loadFromUser(
        uid: user.uid,
        matches: user.favoriteMatches,
        teams: user.favoriteTeams,
        leagues: user.favoriteLeagues,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('المفضلة'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
          tabs: [
            Tab(text: 'المباريات (${favs.favoriteMatches.length})'),
            Tab(text: 'الفرق (${favs.favoriteTeams.length})'),
            Tab(text: 'الدوريات (${favs.favoriteLeagues.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _FavList(
            items: favs.favoriteMatches.toList(),
            emptyTitle: 'لا توجد مباريات مفضلة',
            emptySubtitle: 'أضف مباريات من شاشة المباريات',
            icon: Icons.sports_soccer_rounded,
            onRemove: (id) => favs.toggleMatchFavorite(id),
          ),
          _FavList(
            items: favs.favoriteTeams.toList(),
            emptyTitle: 'لا توجد فرق مفضلة',
            emptySubtitle: 'تابع فرقك المفضلة',
            icon: Icons.groups_rounded,
            onRemove: (id) => favs.toggleTeamFavorite(id),
          ),
          _FavList(
            items: favs.favoriteLeagues.toList(),
            emptyTitle: 'لا توجد دوريات مفضلة',
            emptySubtitle: 'اختر الدوريات التي تهمك',
            icon: Icons.emoji_events_rounded,
            onRemove: (id) => favs.toggleLeagueFavorite(id),
          ),
        ],
      ),
    );
  }
}

class _FavList extends StatelessWidget {
  final List<String> items;
  final String emptyTitle;
  final String emptySubtitle;
  final IconData icon;
  final void Function(String id) onRemove;

  const _FavList({
    required this.items,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.icon,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 42, color: AppTheme.primaryColor),
              ),
              const SizedBox(height: 24),
              Text(emptyTitle, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(emptySubtitle, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final id = items[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(color: AppTheme.cardColor, borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.surfaceColor,
              child: Icon(icon, size: 20, color: AppTheme.primaryColor),
            ),
            title: Text(id),
            trailing: IconButton(
              icon: const Icon(Icons.favorite, color: AppTheme.errorColor),
              onPressed: () => onRemove(id),
            ),
          ),
        );
      },
    );
  }
}
