import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/audio_player_service.dart';
import '../../../data/models/podcast_model.dart';

class PodcastScreen extends StatefulWidget {
  const PodcastScreen({super.key});

  @override
  State<PodcastScreen> createState() => _PodcastScreenState();
}

class _PodcastScreenState extends State<PodcastScreen> {
  final _audio = AudioPlayerService();

  @override
  Widget build(BuildContext context) {
    final episodes = PodcastCatalog.demo;

    return Scaffold(
      appBar: AppBar(title: const Text('البودكاست')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      AppTheme.primaryColor.withOpacity(0.22),
                      AppTheme.secondaryColor.withOpacity(0.18),
                    ]),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('🎙️ GoalZone Podcasts', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      SizedBox(height: 6),
                      Text('تشغيل صوتي حقيقي عبر just_audio — بدّل الروابط بحلقاتك أو RSS.'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ...episodes.map((ep) => _EpisodeTile(episode: ep, audio: _audio)),
              ],
            ),
          ),
          _MiniPlayer(audio: _audio),
        ],
      ),
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  final PodcastEpisode episode;
  final AudioPlayerService audio;
  const _EpisodeTile({required this.episode, required this.audio});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PlayerState>(
      stream: audio.playerStateStream,
      builder: (context, snap) {
        final playing = audio.currentId == episode.id && (snap.data?.playing ?? false);
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(14),
            border: playing ? Border.all(color: AppTheme.primaryColor.withOpacity(0.5)) : null,
          ),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(color: AppTheme.surfaceColor, borderRadius: BorderRadius.circular(12)),
                child: Center(child: Text(episode.imageEmoji ?? '🎧', style: const TextStyle(fontSize: 26))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(episode.showName, style: const TextStyle(color: AppTheme.primaryColor, fontSize: 12, fontWeight: FontWeight.w600)),
                    Text(episode.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text('${episode.duration.inMinutes} د · ${episode.language.toUpperCase()}',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              IconButton(
                onPressed: () async {
                  try {
                    await audio.playUrl(episode.id, episode.audioUrl);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('تعذّر التشغيل: $e')),
                      );
                    }
                  }
                },
                icon: Icon(
                  playing ? Icons.pause_circle_filled : Icons.play_circle_filled,
                  color: AppTheme.primaryColor,
                  size: 42,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MiniPlayer extends StatelessWidget {
  final AudioPlayerService audio;
  const _MiniPlayer({required this.audio});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PlayerState>(
      stream: audio.playerStateStream,
      builder: (context, snap) {
        final st = snap.data;
        final active = audio.currentId != null;
        if (!active) return const SizedBox.shrink();
        final playing = st?.playing ?? false;
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          decoration: const BoxDecoration(
            color: AppTheme.surfaceColor,
            border: Border(top: BorderSide(color: AppTheme.cardColor)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreamBuilder<Duration>(
                  stream: audio.positionStream,
                  builder: (context, posSnap) {
                    return StreamBuilder<Duration?>(
                      stream: audio.durationStream,
                      builder: (context, durSnap) {
                        final pos = posSnap.data ?? Duration.zero;
                        final dur = durSnap.data ?? Duration.zero;
                        final max = dur.inMilliseconds > 0 ? dur.inMilliseconds.toDouble() : 1.0;
                        return Column(
                          children: [
                            Slider(
                              value: pos.inMilliseconds.clamp(0, max.toInt()).toDouble(),
                              max: max,
                              activeColor: AppTheme.primaryColor,
                              onChanged: (v) => audio.seek(Duration(milliseconds: v.toInt())),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_fmt(pos), style: Theme.of(context).textTheme.bodySmall),
                                Text(_fmt(dur), style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(playing ? Icons.pause : Icons.play_arrow, color: AppTheme.primaryColor, size: 36),
                      onPressed: () async {
                        if (playing) {
                          await audio.pause();
                        } else if (audio.currentId != null) {
                          await audio.player.play();
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.stop, color: AppTheme.textSecondary),
                      onPressed: () => audio.stop(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
