class StandingModel {
  final int rank;
  final String teamName;
  final String? teamLogo;
  final int teamId;
  final int played;
  final int win;
  final int draw;
  final int lose;
  final int goalsFor;
  final int goalsAgainst;
  final int goalDiff;
  final int points;
  final String? form; // e.g. "WWDLW"
  final String? description; // e.g. "Promotion - Champions League"

  StandingModel({
    required this.rank,
    required this.teamName,
    this.teamLogo,
    required this.teamId,
    required this.played,
    required this.win,
    required this.draw,
    required this.lose,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.goalDiff,
    required this.points,
    this.form,
    this.description,
  });

  factory StandingModel.fromApi(Map<String, dynamic> json) {
    final team = json['team'];
    final all = json['all'];

    return StandingModel(
      rank: json['rank'] ?? 0,
      teamName: team['name'] ?? '',
      teamLogo: team['logo'],
      teamId: team['id'] ?? 0,
      played: all['played'] ?? 0,
      win: all['win'] ?? 0,
      draw: all['draw'] ?? 0,
      lose: all['lose'] ?? 0,
      goalsFor: all['goals']['for'] ?? 0,
      goalsAgainst: all['goals']['against'] ?? 0,
      goalDiff: json['goalsDiff'] ?? 0,
      points: json['points'] ?? 0,
      form: json['form'],
      description: json['description'],
    );
  }
}
