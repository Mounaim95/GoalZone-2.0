import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/match_model.dart';
import '../../providers/matches_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../../core/services/recommendation_service.dart';
import 'match_detail_screen.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<MatchesProvider>();
      p.fetchLiveMatches();
      p.fetchTodayMatches();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final p = context.read<MatchesProvider>();
    await Future.wait([p.fetchLiveMatches(), p.fetchTodayMatches()]);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MatchesProvider>();
    final favs = context.watch<FavoritesProvider>();

    final live = RecommendationService.rank(
      provider.liveMatches,
      favoriteTeams: favs.favoriteTeams,
      favoriteLeagues: favs.favoriteLeagues,
    );
    final today = RecommendationService.rank(
      provider.todayMatches,
      favoriteTeams: favs.favoriteTeams,
      favoriteLeagues: favs.favoriteLeagues,
    );
    final upcoming = today.where((m) => m.isScheduled).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('المباريات'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
          tabs: [
            Tab(text: 'مباشر (${live.length})'),
            Tab(text: 'اليوم (${today.length})'),
            Tab(text: 'قادمة (${upcoming.length})'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'تحديث',
            onPressed: _refresh,
          ),
        ],
      ),
      body: provider.isLoading && live.isEmpty && today.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              color: AppTheme.primaryColor,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _MatchList(matches: live, empty: 'ماكاينش مباريات مباشرة دابا'),
                  _MatchList(matches: today, empty: 'ماكاينش ماتشات اليوم'),
                  _MatchList(matches: upcoming, empty: 'ماكاينش مباريات قادمة'),
                ],
              ),
            ),
    );
  }
}

class _MatchList extends StatelessWidget {
  final List<MatchModel> matches;
  final String empty;
  const _MatchList({required this.matches, required this.empty});

  @override
  Widget build(BuildContext context) {
    if (matches.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 120),
          Icon(Icons.sports_soccer, size: 56, color: AppTheme.textHint.withOpacity(0.5)),
          const SizedBox(height: 12),
          Center(child: Text(empty, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: matches.length,
      itemBuilder: (context, i) => _LiveMatchTile(match: matches[i]),
    );
  }
}

class _LiveMatchTile extends StatelessWidget {
  final MatchModel match;
  const _LiveMatchTile({required this.match});

  @override
  Widget build(BuildContext context) {
    final m = match;
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MatchDetailScreen(match: m)),
      ),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(14),
          border: m.isLive ? Border.all(color: AppTheme.primaryColor.withOpacity(0.45)) : null,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Text(m.league, style: Theme.of(context).textTheme.bodySmall),
                const Spacer(),
                if (m.isLive)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.circle, size: 7, color: AppTheme.errorColor),
                        const SizedBox(width: 4),
                        Text("${m.minute ?? ''}' LIVE", style: const TextStyle(color: AppTheme.errorColor, fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )
                else
                  Text(
                    m.isFinished ? 'FT' : _hhmm(m.date),
                    style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w600, fontSize: 12),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: Text(m.homeTeam, style: const TextStyle(fontWeight: FontWeight.w600))),
                Text(
                  m.isScheduled ? '-' : '${m.homeScore ?? 0}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text(m.awayTeam, style: const TextStyle(fontWeight: FontWeight.w600))),
                Text(
                  m.isScheduled ? '-' : '${m.awayScore ?? 0}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.touch_app, size: 14, color: AppTheme.textHint),
                const SizedBox(width: 4),
                Text('اضغط للتفاصيل · إحصائيات · زوم', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _hhmm(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
