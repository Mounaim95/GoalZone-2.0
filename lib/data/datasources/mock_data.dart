class MockData {
  static String get _now => DateTime.now().toIso8601String();

  static List<Map<String, dynamic>> get liveMatches {
    final now = DateTime.now();
    return [
      _fx(9001, '2H', 72, 2, 1, 50, 'Manchester City', 40, 'Liverpool', 39, 'Premier League', now),
      _fx(9002, '2H', 81, 1, 1, 541, 'Real Madrid', 529, 'Barcelona', 140, 'La Liga', now),
      _fx(9003, '1H', 28, 0, 0, 157, 'Bayern Munich', 165, 'Dortmund', 78, 'Bundesliga', now),
      _fx(9004, '2H', 55, 3, 2, 489, 'AC Milan', 505, 'Inter', 135, 'Serie A', now),
      _fx(9005, '1H', 12, 1, 0, 85, 'PSG', 81, 'Marseille', 61, 'Ligue 1', now),
    ];
  }

  static List<Map<String, dynamic>> get todayMatches {
    final now = DateTime.now();
    return [
      ...liveMatches,
      _fx(9101, 'NS', null, null, null, 33, 'Man United', 49, 'Chelsea', 39, 'Premier League',
          now.add(const Duration(hours: 2))),
      _fx(9102, 'NS', null, null, null, 42, 'Arsenal', 47, 'Tottenham', 39, 'Premier League',
          now.add(const Duration(hours: 4))),
      _fx(9103, 'FT', 90, 2, 0, 492, 'Napoli', 496, 'Juventus', 135, 'Serie A',
          now.subtract(const Duration(hours: 3))),
      _fx(9104, 'NS', null, null, null, 2, 'Champions placeholder A', 3, 'Champions placeholder B', 2, 'Champions League',
          now.add(const Duration(hours: 6))),
    ];
  }

  static Map<String, dynamic> _fx(
    int id,
    String status,
    int? elapsed,
    int? gh,
    int? ga,
    int hid,
    String hn,
    int aid,
    String an,
    int lid,
    String ln,
    DateTime date,
  ) {
    return {
      'fixture': {
        'id': id,
        'date': date.toIso8601String(),
        'status': {'short': status, 'elapsed': elapsed},
        'venue': {'name': 'Stadium'},
        'referee': 'Ref',
      },
      'teams': {
        'home': {'id': hid, 'name': hn, 'logo': null},
        'away': {'id': aid, 'name': an, 'logo': null},
      },
      'goals': {'home': gh, 'away': ga},
      'league': {'id': lid, 'name': ln, 'logo': null},
    };
  }

  static List<Map<String, dynamic>> get standings => [
        _st(1, 40, 'Liverpool', 38, 22, 15, 12, 2, 1, 35, 13),
        _st(2, 50, 'Manchester City', 36, 20, 15, 11, 3, 1, 33, 13),
        _st(3, 42, 'Arsenal', 33, 15, 15, 10, 3, 2, 28, 13),
        _st(4, 49, 'Chelsea', 31, 12, 15, 9, 4, 2, 27, 15),
        _st(5, 47, 'Tottenham', 27, 8, 15, 8, 3, 4, 25, 17),
        _st(6, 34, 'Newcastle', 26, 6, 15, 7, 5, 3, 22, 16),
        _st(7, 66, 'Aston Villa', 25, 5, 15, 7, 4, 4, 21, 16),
        _st(8, 33, 'Manchester United', 22, 2, 15, 6, 4, 5, 18, 16),
        _st(9, 48, 'West Ham', 20, -1, 15, 5, 5, 5, 17, 18),
        _st(10, 51, 'Brighton', 19, -2, 15, 5, 4, 6, 16, 18),
        _st(11, 45, 'Everton', 18, -3, 15, 4, 6, 5, 15, 18),
        _st(12, 39, 'Wolves', 16, -5, 15, 4, 4, 7, 14, 19),
      ];

  static Map<String, dynamic> _st(
    int rank,
    int tid,
    String name,
    int pts,
    int gd,
    int p,
    int w,
    int d,
    int l,
    int gf,
    int ga,
  ) {
    return {
      'rank': rank,
      'team': {'id': tid, 'name': name, 'logo': null},
      'points': pts,
      'goalsDiff': gd,
      'form': 'WWDLW',
      'description': rank <= 4 ? 'Champions League' : null,
      'all': {
        'played': p,
        'win': w,
        'draw': d,
        'lose': l,
        'goals': {'for': gf, 'against': ga},
      },
    };
  }

  static List<Map<String, dynamic>> eventsFor(String matchId) {
    return [
      {'time': 12, 'type': 'Goal', 'team': 'home', 'player': 'Haaland', 'detail': 'Normal Goal'},
      {'time': 34, 'type': 'Yellow Card', 'team': 'away', 'player': 'Mac Allister', 'detail': ''},
      {'time': 51, 'type': 'Goal', 'team': 'away', 'player': 'Salah', 'detail': 'Penalty'},
      {'time': 67, 'type': 'Goal', 'team': 'home', 'player': 'Foden', 'detail': 'Normal Goal'},
      {'time': 70, 'type': 'Substitution', 'team': 'home', 'player': 'Doku', 'detail': 'In'},
    ];
  }
}
