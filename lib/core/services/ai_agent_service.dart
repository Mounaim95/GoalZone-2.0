import '../../data/local/sql_database.dart';
import '../../data/repositories/matches_repository.dart';
import 'recommendation_service.dart';

class AiAgentService {
  final MatchesRepository _matchesRepo = MatchesRepository();

  Future<void> autoCollectData() async {
    try {
      final live = await _matchesRepo.getLiveMatches();
      for (final m in live) {
        await SqlDatabase.upsertMatch({
          'id': m.id,
          'home_team': m.homeTeam,
          'away_team': m.awayTeam,
          'home_score': m.homeScore,
          'away_score': m.awayScore,
          'league': m.league,
          'status': m.status,
          'match_date': m.date.toIso8601String(),
          'synced_at': DateTime.now().toIso8601String(),
        });
      }
      final today = await _matchesRepo.getMatchesByDate(DateTime.now());
      for (final m in today) {
        await SqlDatabase.upsertMatch({
          'id': m.id,
          'home_team': m.homeTeam,
          'away_team': m.awayTeam,
          'home_score': m.homeScore,
          'away_score': m.awayScore,
          'league': m.league,
          'status': m.status,
          'match_date': m.date.toIso8601String(),
          'synced_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (_) {}
  }

  Future<String> ask(String question) async {
    final q = question.trim().toLowerCase();
    await autoCollectData();
    final summary = await SqlDatabase.aggregateSummary();
    final recent = await SqlDatabase.recentMatches(limit: 12);
    final tips = await RecommendationService.personalTips();
    final liveRows = recent.where((m) => m['status'] == 'live').toList();
    final finished = recent.where((m) => m['status'] == 'finished').toList();

    String answer;

    if (_has(q, ['مرحبا', 'السلام', 'hello', 'hi', 'salut'])) {
      answer = 'أهلاً! أنا وكيل GoalZone.\nكنحدّث SQL المحلي من المباريات ونرتّبها بتوصيات ذكية.\nاسأل: مباشر · توصية · ملخص · نتيجة [فريق]';
    } else if (_has(q, ['مباشر', 'لايف', 'live', 'en direct'])) {
      if (liveRows.isEmpty) {
        answer = 'حالياً ماكاينش لايف في القاعدة.\n${tips.join('\n')}';
      } else {
        final lines = liveRows
            .map((m) => '🔴 ${m['home_team']} ${m['home_score']}-${m['away_score']} ${m['away_team']} — ${m['league']}')
            .join('\n');
        answer = 'المباريات المباشرة:\n$lines\n\n💡 اضغط على المباراة فالتطبيق باش تشوف الأحداث والإحصائيات.';
      }
    } else if (_has(q, ['توصي', 'recommend', 'نصيحة', 'أشوف', 'شنو نشوف'])) {
      if (liveRows.isNotEmpty) {
        final best = liveRows.first;
        answer =
            'التوصية الذكية: تابع **${best['home_team']} vs ${best['away_team']}** (${best['league']}).\nالسبب: مباراة مباشرة + دوري قوي.\n\n${tips.join('\n')}';
      } else if (recent.isNotEmpty) {
        answer = 'ماكاينش لايف. أقرب متابعة: ${recent.first['home_team']} vs ${recent.first['away_team']}.\n${tips.join('\n')}';
      } else {
        answer = 'مازال البيانات كتجمع. جرّب حدّث من زر التحديث فالمباريات.';
      }
    } else if (_has(q, ['ملخص', 'summary', 'إحصا', 'تقرير'])) {
      answer = '''📊 ملخص SQL المحلي
• مباريات مخزّنة: ${summary['matches_stored']}
• مباشرة: ${summary['live_matches']}
• تبرعات (MAD): ${summary['donations_total_mad']}
• نتائج منتهية في العيّنة: ${finished.length}

${tips.join('\n')}''';
    } else if (_has(q, ['liverpool', 'ليفربول', 'city', 'سيتي', 'madrid', 'مدريد', 'barca', 'برشلونة', 'arsenal', 'آرسنال'])) {
      final hit = recent.where((m) {
        final h = (m['home_team'] as String).toLowerCase();
        final a = (m['away_team'] as String).toLowerCase();
        return q.split(' ').any((w) => w.length > 3 && (h.contains(w) || a.contains(w))) ||
            h.contains(q) ||
            a.contains(q) ||
            (q.contains('ليفربول') && (h.contains('liverpool') || a.contains('liverpool'))) ||
            (q.contains('سيتي') && (h.contains('city') || a.contains('city'))) ||
            (q.contains('مدريد') && (h.contains('madrid') || a.contains('madrid'))) ||
            (q.contains('برشلونة') && (h.contains('barcelona') || a.contains('barcelona')));
      }).toList();
      if (hit.isEmpty) {
        answer = 'ما لقيتش هاد الفريق في آخر البيانات. حدّث المباريات وعاود.';
      } else {
        answer = hit
            .map((m) => '${m['home_team']} ${m['home_score'] ?? '-'} - ${m['away_score'] ?? '-'} ${m['away_team']} (${m['status']})')
            .join('\n');
      }
    } else if (_has(q, ['تبرع', 'donation', 'دعم', 'فلوس'])) {
      answer = 'إجمالي التبرعات المسجّلة: ${summary['donations_total_mad']} DH.\nمن القائمة → الدعم والدفع الإلكتروني (Stripe / PayPal / CMI).';
    } else if (_has(q, ['تحديث', 'update', 'refresh'])) {
      await autoCollectData();
      final s2 = await SqlDatabase.aggregateSummary();
      answer = 'تم التحديث ✅\nالمباريات في SQL: ${s2['matches_stored']} | لايف: ${s2['live_matches']}';
    } else {
      answer = '''ما فهمتش مزيان، جرّب واحد من الأوامر:
• مباشر
• توصية
• ملخص
• تحديث
• ليفربول / سيتي / مدريد...

الوكيل كيخدم على بيانات التطبيق المحلية (SQL) + ترتيب توصيات.''';
    }

    await SqlDatabase.logAi(question, answer);
    return answer;
  }

  bool _has(String q, List<String> keys) => keys.any((k) => q.contains(k));
}
