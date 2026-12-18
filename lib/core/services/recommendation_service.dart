import '../../data/models/match_model.dart';
import '../../data/local/sql_database.dart';

/// Lightweight on-device ranking (feature scoring — not a trained neural net).
/// Combines recency, live status, user favorites affinity, and engagement proxies.
class RecommendationService {
  /// Score a match 0..100 for ranking in feeds
  static double scoreMatch(
    MatchModel m, {
    Set<String> favoriteTeams = const {},
    Set<String> favoriteLeagues = const {},
  }) {
    double s = 40;

    if (m.isLive) s += 35;
    if (m.isFinished) s += 5;
    if (m.isScheduled) {
      final hours = m.date.difference(DateTime.now()).inHours.abs();
      if (hours <= 3) s += 20;
      else if (hours <= 12) s += 10;
    }

    // Goal drama
    final gh = m.homeScore ?? 0;
    final ga = m.awayScore ?? 0;
    if ((gh + ga) >= 3) s += 8;
    if ((gh - ga).abs() <= 1 && m.isLive) s += 10;

    // Big leagues boost
    const top = {39, 140, 135, 78, 61, 2, 3};
    if (top.contains(m.leagueId)) s += 12;

    if (favoriteLeagues.contains(m.leagueId.toString())) s += 15;
    if (favoriteTeams.contains(m.homeTeam) || favoriteTeams.contains(m.awayTeam)) s += 20;

    return s.clamp(0, 100);
  }

  static List<MatchModel> rank(
    List<MatchModel> matches, {
    Set<String> favoriteTeams = const {},
    Set<String> favoriteLeagues = const {},
  }) {
    final copy = List<MatchModel>.from(matches);
    copy.sort((a, b) {
      final sb = scoreMatch(b, favoriteTeams: favoriteTeams, favoriteLeagues: favoriteLeagues);
      final sa = scoreMatch(a, favoriteTeams: favoriteTeams, favoriteLeagues: favoriteLeagues);
      return sb.compareTo(sa);
    });
    return copy;
  }

  static Future<List<String>> personalTips() async {
    final summary = await SqlDatabase.aggregateSummary();
    final tips = <String>[];
    tips.add('عندك ${summary['matches_stored']} مباراة محلّلة محلياً.');
    if ((summary['live_matches'] as int) > 0) {
      tips.add('كاينين ${summary['live_matches']} ماتشات مباشرة — ركّز على اللي فيهم تعادل أو أهداف كثيرة.');
    } else {
      tips.add('ماكاينش لايف دابا — تابع المباريات القريبة فـ 3 سوايع الجاية.');
    }
    tips.add('فعّل المفضلة على فرقك باش التوصيات تولّي أدق.');
    return tips;
  }
}
