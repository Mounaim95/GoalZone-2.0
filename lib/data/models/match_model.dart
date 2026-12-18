class MatchModel {
  final String id;
  final String homeTeam;
  final String awayTeam;
  final String? homeTeamLogo;
  final String? awayTeamLogo;
  final int? homeScore;
  final int? awayScore;
  final String status;
  final String? minute;
  final String league;
  final int leagueId;
  final String? leagueLogo;
  final DateTime date;
  final String? venue;
  final String? referee;

  MatchModel({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    this.homeTeamLogo,
    this.awayTeamLogo,
    this.homeScore,
    this.awayScore,
    required this.status,
    this.minute,
    required this.league,
    required this.leagueId,
    this.leagueLogo,
    required this.date,
    this.venue,
    this.referee,
  });

  bool get isLive => status == 'live';
  bool get isFinished => status == 'finished';
  bool get isScheduled => status == 'scheduled';

  static Map<String, dynamic> _map(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  static int? _int(dynamic value) =>
      value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');

  factory MatchModel.fromApi(Map<String, dynamic> json) {
    final fixture = _map(json['fixture']);
    final teams = _map(json['teams']);
    final home = _map(teams['home']);
    final away = _map(teams['away']);
    final goals = _map(json['goals']);
    final league = _map(json['league']);
    final fixtureStatus = _map(fixture['status']);
    final shortStatus = (fixtureStatus['short'] ?? '').toString();

    var status = 'scheduled';
    if (['1H', '2H', 'ET', 'BT', 'P', 'LIVE', 'HT'].contains(shortStatus)) {
      status = 'live';
    } else if (['FT', 'AET', 'PEN'].contains(shortStatus)) {
      status = 'finished';
    } else if (['PST', 'CANC', 'ABD', 'AWD', 'WO'].contains(shortStatus)) {
      status = 'postponed';
    }

    final rawDate = fixture['date']?.toString();
    final parsedDate = DateTime.tryParse(rawDate ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);

    return MatchModel(
      id: (fixture['id'] ?? json['id'] ?? '0').toString(),
      homeTeam: (home['name'] ?? 'Home').toString(),
      awayTeam: (away['name'] ?? 'Away').toString(),
      homeTeamLogo: home['logo']?.toString(),
      awayTeamLogo: away['logo']?.toString(),
      homeScore: _int(goals['home']),
      awayScore: _int(goals['away']),
      status: status,
      minute: fixtureStatus['elapsed']?.toString(),
      league: (league['name'] ?? 'Unknown league').toString(),
      leagueId: _int(league['id']) ?? 0,
      leagueLogo: league['logo']?.toString(),
      date: parsedDate,
      venue: _map(fixture['venue'])['name']?.toString(),
      referee: fixture['referee']?.toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'homeTeam': homeTeam,
        'awayTeam': awayTeam,
        'homeTeamLogo': homeTeamLogo,
        'awayTeamLogo': awayTeamLogo,
        'homeScore': homeScore,
        'awayScore': awayScore,
        'status': status,
        'minute': minute,
        'league': league,
        'leagueId': leagueId,
        'leagueLogo': leagueLogo,
        'date': date.toIso8601String(),
        'venue': venue,
        'referee': referee,
      };
}
