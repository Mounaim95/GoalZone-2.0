import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/recommendation_service.dart';
import '../../../core/services/update_service.dart';
import '../../../core/services/i18n.dart';
import '../../../core/services/locale_service.dart';
import '../../../data/models/match_model.dart';
import '../../providers/matches_provider.dart';
import '../../providers/favorites_provider.dart';
import '../matches/matches_screen.dart';
import '../matches/match_detail_screen.dart';
import '../standings/standings_screen.dart';
import '../news/news_screen.dart';
import '../favorites/favorites_screen.dart';
import '../profile/profile_screen.dart';
import '../podcast/podcast_screen.dart';
import '../ai/ai_assistant_screen.dart';
import '../support/support_screen.dart';
import '../../../core/services/goal_watcher_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final p = context.read<MatchesProvider>();
      await p.fetchLiveMatches();
      await p.fetchTodayMatches();
      if (mounted) UpdateService.showIfNeeded(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      const _HomeTab(),
      const MatchesScreen(),
      const StandingsScreen(),
      const NewsScreen(),
      const FavoritesScreen(),
    ];

    return Scaffold(
      drawer: _drawer(context),
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.sports_soccer_rounded), label: 'المباريات'),
          BottomNavigationBarItem(icon: Icon(Icons.leaderboard_rounded), label: 'الترتيب'),
          BottomNavigationBarItem(icon: Icon(Icons.newspaper_rounded), label: 'الأخبار'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_rounded), label: 'المفضلة'),
        ],
      ),
    );
  }

  Drawer _drawer(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.surfaceColor,
      child: SafeArea(
        child: ListView(
          children: [
            DrawerHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: AppTheme.primaryColor, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.sports_soccer, color: Colors.black),
                  ),
                  const SizedBox(height: 12),
                  const Text('GoalZone', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                  Text('v${AppConstants.appVersion} · Live', style: const TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
            ),
            _item(Icons.mic, 'البودكاست', () => _go(context, const PodcastScreen())),
            _item(Icons.smart_toy, 'مساعد AI', () => _go(context, const AiAssistantScreen())),
            _item(Icons.payments, 'الدعم والدفع', () => _go(context, const SupportScreen())),
            _item(Icons.system_update, 'التحقق من التحديث', () {
              Navigator.pop(context);
              if (UpdateService.isUpdateAvailable()) {
                UpdateService.showIfNeeded(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('عندك آخر إصدار')),
                );
              }
            }),
            _item(Icons.notifications_active, 'تجربة إشعار هدف', () async {
              Navigator.pop(context);
              await GoalWatcherService().demoGoalNotification();
            }),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('اللغة'),
              subtitle: Text(LocaleService.labels[I18n.lang] ?? I18n.lang),
              onTap: () => _lang(context),
            ),
            _item(Icons.person_outline, 'حسابي', () => _go(context, const ProfileScreen())),
          ],
        ),
      ),
    );
  }

  ListTile _item(IconData icon, String title, VoidCallback onTap) => ListTile(
        leading: Icon(icon, color: AppTheme.primaryColor),
        title: Text(title),
        onTap: onTap,
      );

  void _go(BuildContext context, Widget page) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void _lang(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardColor,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: LocaleService.supported.map((loc) {
            return ListTile(
              title: Text(LocaleService.labels[loc.languageCode]!),
              trailing: I18n.lang == loc.languageCode ? const Icon(Icons.check, color: AppTheme.primaryColor) : null,
              onTap: () async {
                await I18n.load(loc.languageCode);
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) setState(() {});
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MatchesProvider>();
    final favs = context.watch<FavoritesProvider>();
    final live = RecommendationService.rank(
      provider.liveMatches,
      favoriteTeams: favs.favoriteTeams,
      favoriteLeagues: favs.favoriteLeagues,
    );

    return SafeArea(
      child: RefreshIndicator(
        color: AppTheme.primaryColor,
        onRefresh: () async {
          await provider.fetchLiveMatches();
          await provider.fetchTodayMatches();
        },
        child: CustomScrollView(
          slivers: [
           SliverAppBar(
              floating: true,
              title: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: AppTheme.primaryColor, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.sports_soccer, color: Colors.black, size: 22),
                  ),
                  const SizedBox(width: 10),
                  const Text('GoalZone', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(width: 8),
                  if (live.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: AppTheme.errorColor.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                      child: Text('${live.length} LIVE', style: const TextStyle(color: AppTheme.errorColor, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () async {
                    await provider.fetchLiveMatches();
                    await provider.fetchTodayMatches();
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.smart_toy_outlined),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AiAssistantScreen())),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    _q(context, Icons.mic, 'بودكاست', const PodcastScreen()),
                    _q(context, Icons.payments, 'دفع', const SupportScreen()),
                    _q(context, Icons.smart_toy, 'AI', const AiAssistantScreen()),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: FutureBuilder<List<String>>(
                future: RecommendationService.personalTips(),
                builder: (context, snap) {
                  final tips = snap.data ?? [];
                  if (tips.isEmpty) return const SizedBox.shrink();
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.primaryColor.withOpacity(0.25)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(children: [
                          Icon(Icons.auto_awesome, size: 16, color: AppTheme.primaryColor),
                          SizedBox(width: 6),
                          Text('توصيات ذكية', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                        ]),
                        const SizedBox(height: 6),
                        ...tips.map((t) => Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text('• $t', style: Theme.of(context).textTheme.bodySmall),
                            )),
                      ],
                    ),
                  );
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Text('مباشر الآن', style: Theme.of(context).textTheme.titleLarge),
                    const Spacer(),
                    if (provider.lastUpdated != null)
                      Text(
                        'حدّث ${_fmt(provider.lastUpdated!)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ),
            if (provider.isLoading && live.isEmpty)
              const SliverToBoxAdapter(child: Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())))
            else if (live.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('ماكاينش لايف — سحب لتحديث أو زيد API key', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                ),
              )
            else
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 150,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: live.length,
                    itemBuilder: (context, i) => _LiveCard(match: live[i]),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Text('اليوم', style: Theme.of(context).textTheme.titleLarge),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final list = provider.todayMatches;
                  if (i >= list.length) return null;
                  final m = list[i];
                  return InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchDetailScreen(match: m))),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: AppTheme.cardColor, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          if (m.isLive) const Icon(Icons.circle, size: 8, color: AppTheme.errorColor),
                          if (m.isLive) const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${m.homeTeam}  ${m.isScheduled ? 'vs' : '${m.homeScore}-${m.awayScore}'}  ${m.awayTeam}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(m.isLive ? "${m.minute}'" : (m.isFinished ? 'FT' : ''), style: const TextStyle(color: AppTheme.primaryColor, fontSize: 12)),
                        ],
                      ),
                    ),
                  );
                },
                childCount: provider.todayMatches.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        ),
      ),
    );
  }

  Widget _q(BuildContext context, IconData icon, String label, Widget page) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(color: AppTheme.cardColor, borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              Icon(icon, color: AppTheme.primaryColor),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 12)),
            ]),
          ),
        ),
      ),
    );
  }

  String _fmt(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

class _LiveCard extends StatelessWidget {
  final MatchModel match;
  const _LiveCard({required this.match});

  @override
  Widget build(BuildContext context) {
    final m = match;
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchDetailScreen(match: m))),
      child: Container(
        width: 260,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.primaryColor.withOpacity(0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.circle, size: 8, color: AppTheme.errorColor),
              const SizedBox(width: 6),
              Text("LIVE ${m.minute ?? ''}'", style: const TextStyle(color: AppTheme.errorColor, fontWeight: FontWeight.bold, fontSize: 12)),
              const Spacer(),
              Flexible(child: Text(m.league, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall)),
            ]),
            const Spacer(),
            Text('${m.homeTeam}  ${m.homeScore}', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('${m.awayTeam}  ${m.awayScore}', style: const TextStyle(fontWeight: FontWeight.w700)),
            const Spacer(),
            const Text('تفاصيل · أحداث · زوم إحصائيات', style: TextStyle(fontSize: 11, color: AppTheme.textHint)),
          ],
        ),
      ),
    );
  }
}
