import '../../core/constants/app_constants.dart';

class PodcastEpisode {
  final String id;
  final String title;
  final String showName;
  final String description;
  final String audioUrl;
  final String? imageEmoji;
  final Duration duration;
  final DateTime publishedAt;
  final String language;

  PodcastEpisode({
    required this.id,
    required this.title,
    required this.showName,
    required this.description,
    required this.audioUrl,
    this.imageEmoji,
    required this.duration,
    required this.publishedAt,
    this.language = 'ar',
  });
}

class PodcastCatalog {
  static List<PodcastEpisode> demo = [
    PodcastEpisode(
      id: '1',
      title: 'تحليل الجولة — البريميرليغ',
      showName: 'GoalZone Talk',
      description: 'ملخص المباريات والأهداف وأبرز اللحظات.',
      audioUrl: AppConstants.sampleAudio1,
      imageEmoji: '🎙️',
      duration: const Duration(minutes: 6),
      publishedAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    PodcastEpisode(
      id: '2',
      title: 'كلاسيكو — أرقام ومواجهات',
      showName: 'GoalZone Talk',
      description: 'ريال vs برشلونة: التحليل الصوتي.',
      audioUrl: AppConstants.sampleAudio2,
      imageEmoji: '⚽',
      duration: const Duration(minutes: 7),
      publishedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    PodcastEpisode(
      id: '3',
      title: 'NBA Weekly highlights talk',
      showName: 'GoalZone International',
      description: 'English episode — performances & standings.',
      audioUrl: AppConstants.sampleAudio3,
      imageEmoji: '🏀',
      duration: const Duration(minutes: 5),
      publishedAt: DateTime.now().subtract(const Duration(days: 2)),
      language: 'en',
    ),
  ];
}
