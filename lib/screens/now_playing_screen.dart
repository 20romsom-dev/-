import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../models/audio_models.dart';
import '../services/audio_player_service.dart';
import '../services/library_service.dart';
import '../theme/app_theme.dart';

class NowPlayingScreen extends StatelessWidget {
  final AudioPlayerService player;
  final LibraryService library;

  const NowPlayingScreen({
    super.key,
    required this.player,
    required this.library,
  });

  String _formatDuration(Duration? d) {
    if (d == null) return '00:00';
    final hours = d.inHours;
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) return '$hours:$mins:$secs';
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnimatedBuilder(
        animation: Listenable.merge([player, library]),
        builder: (context, _) {
          final track = player.currentTrack;
          if (track == null) {
            return const Scaffold(
              body: Center(child: Text('لا يوجد مقطع قيد التشغيل')),
            );
          }

          final gradient = track.category.gradientColors;
          final isFav = library.isFavorite(track.id);

          return Scaffold(
            body: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    gradient.first.withValues(alpha: 0.75),
                    AppTheme.bgMidnight,
                    AppTheme.bgMidnight,
                  ],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Column(
                    children: [
                      // Top bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
                          ),
                          Column(
                            children: [
                              Text(
                                track.category.arabicTitle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: track.hasOfflineFile
                                      ? AppTheme.emeraldAccent.withValues(alpha: 0.2)
                                      : AppTheme.amberPrimary.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  track.hasOfflineFile ? 'أوفلاين ✓' : 'بث أونلاين',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: track.hasOfflineFile
                                        ? AppTheme.emeraldAccent
                                        : AppTheme.amberLight,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: () => _showSleepTimerSheet(context),
                            icon: Icon(
                              Icons.bedtime_rounded,
                              color: player.sleepRemaining != null
                                  ? AppTheme.amberPrimary
                                  : AppTheme.textPrimary,
                            ),
                            tooltip: 'مؤقت النوم',
                          ),
                        ],
                      ),

                      if (player.sleepRemaining != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            'مؤقت النوم: ${_formatDuration(player.sleepRemaining)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.amberLight,
                            ),
                          ),
                        ),

                      const Spacer(),

                      // Glowing vinyl-inspired artwork
                      Container(
                        width: 240,
                        height: 240,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: gradient,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: track.category.accentColor.withValues(alpha: 0.35),
                              blurRadius: 48,
                              spreadRadius: 6,
                            ),
                          ],
                          border: Border.all(
                            color: AppTheme.amberPrimary.withValues(alpha: 0.4),
                            width: 3,
                          ),
                        ),
                        child: Center(
                          child: Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.bgMidnight.withValues(alpha: 0.85),
                              border: Border.all(
                                color: AppTheme.amberPrimary,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              track.category.icon,
                              size: 44,
                              color: AppTheme.amberLight,
                            ),
                          ),
                        ),
                      ),

                      const Spacer(),

                      // Track info & favorite
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  track.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  track.artist,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => library.toggleFavorite(track.id),
                            icon: Icon(
                              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              color: isFav ? AppTheme.roseAccent : AppTheme.textSecondary,
                              size: 28,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Seek bar
                      StreamBuilder<Duration>(
                        stream: player.positionStream,
                        builder: (context, posSnap) {
                          return StreamBuilder<Duration?>(
                            stream: player.durationStream,
                            builder: (context, durSnap) {
                              final pos = posSnap.data ?? Duration.zero;
                              final dur = durSnap.data ?? const Duration(seconds: 1);
                              final maxMs = dur.inMilliseconds > 0
                                  ? dur.inMilliseconds.toDouble()
                                  : 1.0;
                              final curMs =
                                  pos.inMilliseconds.clamp(0, maxMs.toInt()).toDouble();

                              return Column(
                                children: [
                                  SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      activeTrackColor: AppTheme.amberPrimary,
                                      inactiveTrackColor: Colors.white12,
                                      thumbColor: AppTheme.amberLight,
                                      trackHeight: 4,
                                    ),
                                    child: Slider(
                                      value: curMs,
                                      max: maxMs,
                                      onChanged: (v) =>
                                          player.seek(Duration(milliseconds: v.toInt())),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 6),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          _formatDuration(pos),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                        Text(
                                          _formatDuration(dur),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),

                      const SizedBox(height: 16),

                      // Playback controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton(
                            onPressed: player.toggleShuffle,
                            icon: Icon(
                              Icons.shuffle_rounded,
                              color: player.isShuffle
                                  ? AppTheme.amberPrimary
                                  : AppTheme.textSecondary,
                            ),
                          ),
                          IconButton(
                            onPressed: player.playPrevious,
                            icon: const Icon(Icons.skip_next_rounded, size: 36),
                          ),
                          Container(
                            width: 72,
                            height: 72,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [AppTheme.amberPrimary, AppTheme.amberLight],
                              ),
                            ),
                            child: IconButton(
                              onPressed: player.togglePlayPause,
                              icon: player.isLoading
                                  ? const SizedBox(
                                      width: 28,
                                      height: 28,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: AppTheme.bgMidnight,
                                      ),
                                    )
                                  : Icon(
                                      player.isPlaying
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                      size: 40,
                                      color: AppTheme.bgMidnight,
                                    ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => player.playNext(),
                            icon: const Icon(Icons.skip_previous_rounded, size: 36),
                          ),
                          IconButton(
                            onPressed: player.cycleLoopMode,
                            icon: Icon(
                              player.loopMode == LoopMode.one
                                  ? Icons.repeat_one_rounded
                                  : Icons.repeat_rounded,
                              color: player.loopMode != LoopMode.off
                                  ? AppTheme.amberPrimary
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showSleepTimerSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'مؤقت النوم التلقائي',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              for (final mins in [10, 15, 30, 60])
                ListTile(
                  leading: const Icon(Icons.timer_outlined, color: AppTheme.amberPrimary),
                  title: Text('إيقاف بعد $mins دقيقة'),
                  onTap: () {
                    player.setSleepTimer(Duration(minutes: mins));
                    Navigator.pop(ctx);
                  },
                ),
              if (player.sleepRemaining != null)
                ListTile(
                  leading: const Icon(Icons.cancel_outlined, color: AppTheme.roseAccent),
                  title: const Text('إلغاء المؤقت'),
                  onTap: () {
                    player.setSleepTimer(null);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
