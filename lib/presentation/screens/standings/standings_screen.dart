import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class StandingsScreen extends StatefulWidget {
  const StandingsScreen({super.key});

  @override
  State<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends State<StandingsScreen> {
  String _selectedLeague = 'Premier League';

  final List<Map<String, dynamic>> _standings = [
    {'pos': 1, 'team': 'ليفربول', 'p': 15, 'w': 12, 'd': 2, 'l': 1, 'gd': 22, 'pts': 38},
    {'pos': 2, 'team': 'مانشستر سيتي', 'p': 15, 'w': 11, 'd': 3, 'l': 1, 'gd': 20, 'pts': 36},
    {'pos': 3, 'team': 'آرسنال', 'p': 15, 'w': 10, 'd': 3, 'l': 2, 'gd': 15, 'pts': 33},
    {'pos': 4, 'team': 'تشيلسي', 'p': 15, 'w': 9, 'd': 4, 'l': 2, 'gd': 12, 'pts': 31},
    {'pos': 5, 'team': 'توتنهام', 'p': 15, 'w': 8, 'd': 3, 'l': 4, 'gd': 8, 'pts': 27},
    {'pos': 6, 'team': 'نيوكاسل', 'p': 15, 'w': 7, 'd': 5, 'l': 3, 'gd': 6, 'pts': 26},
    {'pos': 7, 'team': 'أستون فيلا', 'p': 15, 'w': 7, 'd': 4, 'l': 4, 'gd': 5, 'pts': 25},
    {'pos': 8, 'team': 'مانشستر يونايتد', 'p': 15, 'w': 6, 'd': 4, 'l': 5, 'gd': 2, 'pts': 22},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الترتيب'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // League selector
          Container(
            height: 50,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                'Premier League',
                'La Liga',
                'Serie A',
                'Bundesliga',
                'Ligue 1',
                'Champions League'
              ]
                  .map((league) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(league),
                          selected: _selectedLeague == league,
                          onSelected: (_) =>
                              setState(() => _selectedLeague = league),
                          selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                          labelStyle: TextStyle(
                            color: _selectedLeague == league
                                ? AppTheme.primaryColor
                                : AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),

          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppTheme.surfaceColor,
            child: Row(
              children: [
                const SizedBox(width: 30, child: Text('#', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                const Expanded(child: Text('الفريق', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                _headerCell('ل'),
                _headerCell('ف'),
                _headerCell('ت'),
                _headerCell('خ'),
                _headerCell('±'),
                _headerCell('ن', isLast: true),
              ],
            ),
          ),

          // Standings List
          Expanded(
            child: ListView.builder(
              itemCount: _standings.length,
              itemBuilder: (context, index) {
                final team = _standings[index];
                final isTop4 = team['pos'] <= 4;
                final isRelegation = team['pos'] >= 18;

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: index.isEven ? AppTheme.cardColor : Colors.transparent,
                    border: Border(
                      right: BorderSide(
                        color: isTop4
                            ? AppTheme.primaryColor
                            : isRelegation
                                ? AppTheme.errorColor
                                : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 30,
                        child: Text(
                          '${team['pos']}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isTop4
                                ? AppTheme.primaryColor
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: AppTheme.surfaceColor,
                              child: Text(
                                team['team'][0],
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                team['team'],
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _dataCell('${team['p']}'),
                      _dataCell('${team['w']}'),
                      _dataCell('${team['d']}'),
                      _dataCell('${team['l']}'),
                      _dataCell('${team['gd']}'),
                      _dataCell('${team['pts']}', isBold: true),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerCell(String text, {bool isLast = false}) {
    return SizedBox(
      width: 28,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  Widget _dataCell(String text, {bool isBold = false}) {
    return SizedBox(
      width: 28,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          color: isBold ? AppTheme.primaryColor : null,
          fontSize: 13,
        ),
      ),
    );
  }
}
