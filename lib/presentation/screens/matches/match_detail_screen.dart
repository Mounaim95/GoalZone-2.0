import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/match_model.dart';
import '../../../data/repositories/matches_repository.dart';
import '../../../data/datasources/mock_data.dart';

class MatchDetailScreen extends StatefulWidget {
  final MatchModel match;
  const MatchDetailScreen({super.key, required this.match});

  @override
  State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  Timer? _ticker;
  int _pulse = 0;
  List<Map<String, dynamic>> _events = [];
  bool _loadingEvents = true;
  final _repo = MatchesRepository();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    if (widget.match.isLive) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _pulse++);
      });
    }
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    final id = int.tryParse(widget.match.id);
    List<Map<String, dynamic>> events;
    if (id != null) {
      events = await _repo.getMatchEvents(id);
    } else {
      events = MockData.eventsFor(widget.match.id);
    }
    if (mounted) {
      setState(() {
        _events = events;
        _loadingEvents = false;
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.match;

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppTheme.backgroundColor,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.secondaryColor.withOpacity(0.6),
                      AppTheme.backgroundColor,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
                    child: Column(
                      children: [
                        Text(m.league, style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: _team(m.homeTeam)),
                            Column(
                              children: [
                                if (m.isLive)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.errorColor.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Opacity(
                                          opacity: _pulse.isEven ? 1 : 0.35,
                                          child: const Icon(Icons.circle, size: 8, color: AppTheme.errorColor),
                                        ),
                                        const SizedBox(width: 6),
                                        Text("${m.minute ?? '--'}'", style: const TextStyle(color: AppTheme.errorColor, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  )
                                else
                                  Text(m.isFinished ? 'FT' : _time(m.date), style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 8),
                                Text(
                                  m.isScheduled ? 'VS' : '${m.homeScore ?? 0} - ${m.awayScore ?? 0}',
                                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: m.isLive ? AppTheme.primaryColor : null,
                                      ),
                                ),
                              ],
                            ),
                            Expanded(child: _team(m.awayTeam)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.zoom_in_map_rounded),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: AppTheme.cardColor,
                    isScrollControlled: true,
                    builder: (_) => const _StatsZoomSheet(),
                  );
                },
              ),
              IconButton(icon: const Icon(Icons.share_rounded), onPressed: () {}),
            ],
            bottom: TabBar(
              controller: _tabs,
              indicatorColor: AppTheme.primaryColor,
              labelColor: AppTheme.primaryColor,
              unselectedLabelColor: AppTheme.textSecondary,
              tabs: const [Tab(text: 'أحداث'), Tab(text: 'إحصائيات'), Tab(text: 'تشكيلة')],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            _loadingEvents
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _events.length,
                    itemBuilder: (context, i) {
                      final e = _events[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 44,
                              child: Text("${e['time'] ?? '-'}'", style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
                            ),
                            Icon(_icon('${e['type']}'), size: 18, color: AppTheme.textSecondary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text('${e['player'] ?? ''} — ${e['type'] ?? ''}${e['detail'] != null && '${e['detail']}'.isNotEmpty ? ' (${e['detail']})' : ''}'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
            const _StatsZoomSheet(embedded: true),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _lineup('Home — ${m.homeTeam}', ['GK', 'DF', 'DF', 'DF', 'DF', 'MF', 'MF', 'MF', 'FW', 'FW', 'FW']),
                const SizedBox(height: 16),
                _lineup('Away — ${m.awayTeam}', ['GK', 'DF', 'DF', 'DF', 'DF', 'MF', 'MF', 'MF', 'FW', 'FW', 'FW']),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _team(String name) => Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppTheme.cardColor,
            child: Text(name.isNotEmpty ? name[0] : '?', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          ),
          const SizedBox(height: 8),
          Text(name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      );

  Widget _lineup(String title, List<String> players) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppTheme.cardColor, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
            const SizedBox(height: 10),
            ...players.asMap().entries.map((e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text('${e.key + 1}. ${e.value}'),
                )),
          ],
        ),
      );

  IconData _icon(String type) {
    if (type.contains('Goal')) return Icons.sports_soccer;
    if (type.contains('Card')) return Icons.square;
    if (type.contains('subst') || type.contains('Sub')) return Icons.swap_horiz;
    return Icons.circle;
  }

  String _time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

class _StatsZoomSheet extends StatelessWidget {
  final bool embedded;
  const _StatsZoomSheet({this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Possession', 58, 42),
      ('Shots', 14, 9),
      ('On target', 6, 3),
      ('Corners', 7, 4),
      ('Fouls', 11, 13),
    ];
    final content = ListView(
      shrinkWrap: true,
      physics: embedded ? null : const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        if (!embedded) const Text('إحصائيات موسّعة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        if (!embedded) const SizedBox(height: 16),
        ...rows.map((r) {
          final total = (r.$2 + r.$3).clamp(1, 99999);
          final left = r.$2 / total;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${r.$2}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(r.$1, style: Theme.of(context).textTheme.bodySmall),
                    Text('${r.$3}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    height: 8,
                    child: Row(children: [
                      Expanded(flex: (left * 100).round(), child: Container(color: AppTheme.primaryColor)),
                      Expanded(flex: 100 - (left * 100).round(), child: Container(color: AppTheme.accentColor.withOpacity(0.7))),
                    ]),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
    if (embedded) return content;
    return SizedBox(height: MediaQuery.of(context).size.height * 0.5, child: content);
  }
}
