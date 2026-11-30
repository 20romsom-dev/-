import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/audio_models.dart';
import '../services/audio_player_service.dart';
import '../services/library_service.dart';
import '../theme/app_theme.dart';
import 'import_dialogs.dart';
import 'now_playing_screen.dart';

class FolderDetailScreen extends StatefulWidget {
  final AudioFolder folder;
  final LibraryService library;
  final AudioPlayerService player;

  const FolderDetailScreen({
    super.key,
    required this.folder,
    required this.library,
    required this.player,
  });

  @override
  State<FolderDetailScreen> createState() => _FolderDetailScreenState();
}

class _FolderDetailScreenState extends State<FolderDetailScreen> {
  String _query = '';
  String _filterMode = 'all'; // 'all' | 'offline' | 'online'
  bool _batchDownloading = false;

  Future<void> _launchOnlineSearch(String query) async {
    final encoded = Uri.encodeQueryComponent(query);
    final uri = Uri.parse('https://www.youtube.com/results?search_query=$encoded');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر فتح المشغل الأونلاين')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final folder = widget.folder;
    final gradient = folder.category.gradientColors;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnimatedBuilder(
        animation: Listenable.merge([widget.library, widget.player]),
        builder: (context, _) {
          final allTracks = widget.library.getTracksForFolder(folder.id);
          final offlineCount = allTracks.where((t) => t.hasOfflineFile).length;
          final onlineDownloadableCount = allTracks
              .where((t) => !t.hasOfflineFile && t.hasOnlineSource)
              .length;

          final filtered = allTracks.where((t) {
            if (_filterMode == 'offline' && !t.hasOfflineFile) return false;
            if (_filterMode == 'online' &&
                (t.hasOfflineFile || !t.hasOnlineSource)) {
              return false;
            }
            if (_query.isNotEmpty &&
                !t.title.toLowerCase().contains(_query.toLowerCase())) {
              return false;
            }
            return true;
          }).toList();

          return Scaffold(
            body: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 195,
                  pinned: true,
                  backgroundColor: AppTheme.bgMidnight,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            gradient.first,
                            gradient.last.withValues(alpha: 0.7),
                            AppTheme.bgMidnight,
                          ],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 84, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.black26,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.15),
                                  ),
                                ),
                                child: Icon(
                                  folder.icon,
                                  size: 30,
                                  color: AppTheme.amberLight,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      folder.name,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      folder.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            children: [
                              _Badge(
                                label: '$offlineCount أوفلاين جاهز',
                                color: AppTheme.emeraldAccent,
                              ),
                              _Badge(
                                label: '${allTracks.length} مقطع',
                                color: AppTheme.amberPrimary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Action bar: Play Offline / Batch Download / Import MP3 / Import ZIP / Add URL
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              if (offlineCount > 0)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.amberPrimary,
                                      foregroundColor: AppTheme.bgMidnight,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () {
                                      final offlineList = allTracks
                                          .where((t) => t.hasOfflineFile)
                                          .toList();
                                      if (offlineList.isNotEmpty) {
                                        widget.player.playTrack(
                                          offlineList.first,
                                          playlist: offlineList,
                                        );
                                      }
                                    },
                                    icon: const Icon(Icons.play_arrow_rounded),
                                    label: const Text(
                                      'تشغيل الأوفلاين',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              if (folder.category != MediaCategory.quran)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.roseAccent,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () => _launchOnlineSearch(
                                      '${folder.name} playlist اغاني كاملة',
                                    ),
                                    icon: const Icon(Icons.play_circle_fill_rounded,
                                        size: 20),
                                    label: const Text(
                                      'بلايليست أونلاين',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              if (onlineDownloadableCount > 0)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppTheme.emeraldAccent,
                                      side: const BorderSide(
                                          color: AppTheme.emeraldAccent),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: _batchDownloading
                                        ? null
                                        : () async {
                                            setState(() => _batchDownloading = true);
                                            final count = await widget.library
                                                .downloadFolderBatch(folder.id,
                                                    maxCount: 120);
                                            if (mounted) {
                                              setState(
                                                  () => _batchDownloading = false);
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                      'تم تحميل $count مقطع أوفلاين بنجاح!'),
                                                ),
                                              );
                                            }
                                          },
                                    icon: _batchDownloading
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppTheme.emeraldAccent,
                                            ),
                                          )
                                        : const Icon(Icons.download_for_offline_rounded),
                                    label: Text(_batchDownloading
                                        ? 'جاري التحميل...'
                                        : 'تحميل الكل أوفلاين'),
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppTheme.amberLight,
                                    side: BorderSide(
                                        color: Colors.white.withValues(alpha: 0.2)),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: () async {
                                    final n = await widget.library
                                        .importLocalAudioFiles(folder.id);
                                    if (context.mounted && n > 0) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'تم استيراد $n ملف صوتي أوفلاين إلى ${folder.name}'),
                                        ),
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.audio_file_rounded, size: 18),
                                  label: const Text('استيراد MP3'),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppTheme.amberLight,
                                    side: BorderSide(
                                        color: Colors.white.withValues(alpha: 0.2)),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: () async {
                                    final n = await widget.library
                                        .importZipPack(targetFolderId: folder.id);
                                    if (context.mounted && n > 0) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'تم فك ضغط $n ملف أوفلاين في ${folder.name}'),
                                        ),
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.folder_zip_rounded, size: 18),
                                  label: const Text('استيراد ZIP'),
                                ),
                              ),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white70,
                                  side: BorderSide(
                                      color: Colors.white.withValues(alpha: 0.2)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () => showImportUrlSheet(
                                  context,
                                  library: widget.library,
                                  folder: folder,
                                ),
                                icon: const Icon(Icons.add_link_rounded, size: 18),
                                label: const Text('رابط أونلاين'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          onChanged: (v) => setState(() => _query = v),
                          decoration: const InputDecoration(
                            hintText: 'ابحث داخل الفولدر...',
                            prefixIcon: Icon(Icons.search_rounded),
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ChoiceChip(
                                label: Text('الكل (${allTracks.length})'),
                                selected: _filterMode == 'all',
                                selectedColor: AppTheme.amberPrimary,
                                labelStyle: TextStyle(
                                  color: _filterMode == 'all'
                                      ? AppTheme.bgMidnight
                                      : AppTheme.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                                onSelected: (_) =>
                                    setState(() => _filterMode = 'all'),
                              ),
                              const SizedBox(width: 8),
                              ChoiceChip(
                                label: Text('محمّل أوفلاين ✓ ($offlineCount)'),
                                selected: _filterMode == 'offline',
                                selectedColor:
                                    AppTheme.emeraldAccent.withValues(alpha: 0.25),
                                labelStyle: const TextStyle(
                                  color: AppTheme.emeraldAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                                onSelected: (_) =>
                                    setState(() => _filterMode = 'offline'),
                              ),
                              const SizedBox(width: 8),
                              ChoiceChip(
                                label: Text(
                                    'يحتاج نت ☁ ($onlineDownloadableCount)'),
                                selected: _filterMode == 'online',
                                selectedColor:
                                    AppTheme.amberPrimary.withValues(alpha: 0.25),
                                labelStyle: const TextStyle(
                                  color: AppTheme.amberLight,
                                  fontWeight: FontWeight.bold,
                                ),
                                onSelected: (_) =>
                                    setState(() => _filterMode = 'online'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Track list
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final track = filtered[index];
                      final isCurrent = widget.player.currentTrack?.id == track.id;
                      final dlProgress =
                          widget.library.getDownloadProgress(track.id);
                      final isFav = widget.library.isFavorite(track.id);

                      return Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? AppTheme.amberPrimary.withValues(alpha: 0.14)
                                : AppTheme.surfaceDark,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isCurrent
                                  ? AppTheme.amberPrimary.withValues(alpha: 0.5)
                                  : track.hasOfflineFile
                                      ? AppTheme.emeraldAccent
                                          .withValues(alpha: 0.25)
                                      : Colors.white.withValues(alpha: 0.05),
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 4),
                            onTap: () async {
                              if (!track.isPlayable) {
                                await _launchOnlineSearch(
                                  '${track.artist} ${track.title}',
                                );
                                return;
                              }
                              final ok = await widget.player
                                  .playTrack(track, playlist: filtered);
                              if (ok && context.mounted) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => NowPlayingScreen(
                                      player: widget.player,
                                      library: widget.library,
                                    ),
                                  ),
                                );
                              }
                            },
                            leading: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: track.hasOfflineFile
                                    ? AppTheme.emeraldAccent.withValues(alpha: 0.18)
                                    : track.hasOnlineSource
                                        ? AppTheme.amberPrimary
                                            .withValues(alpha: 0.15)
                                        : AppTheme.roseAccent
                                            .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isCurrent && widget.player.isPlaying
                                    ? Icons.graphic_eq_rounded
                                    : track.hasOfflineFile
                                        ? Icons.offline_pin_rounded
                                        : track.hasOnlineSource
                                            ? Icons.cloud_queue_rounded
                                            : Icons.play_circle_outline_rounded,
                                color: isCurrent
                                    ? AppTheme.amberLight
                                    : track.hasOfflineFile
                                        ? AppTheme.emeraldAccent
                                        : track.hasOnlineSource
                                            ? AppTheme.amberPrimary
                                            : AppTheme.roseAccent,
                              ),
                            ),
                            title: Text(
                              track.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: isCurrent
                                    ? AppTheme.amberLight
                                    : AppTheme.textPrimary,
                              ),
                            ),
                            subtitle: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: track.hasOfflineFile
                                        ? AppTheme.emeraldAccent
                                            .withValues(alpha: 0.18)
                                        : track.hasOnlineSource
                                            ? AppTheme.amberPrimary
                                                .withValues(alpha: 0.18)
                                            : AppTheme.roseAccent
                                                .withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    track.hasOfflineFile
                                        ? 'محمّل أوفلاين ✓'
                                        : track.hasOnlineSource
                                            ? 'يحتاج نت ☁'
                                            : 'بلايليست أونلاين ▶',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: track.hasOfflineFile
                                          ? AppTheme.emeraldAccent
                                          : track.hasOnlineSource
                                              ? AppTheme.amberLight
                                              : AppTheme.roseAccent,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    track.artist,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (dlProgress != null)
                                  SizedBox(
                                    width: 28,
                                    height: 28,
                                    child: CircularProgressIndicator(
                                      value: dlProgress,
                                      strokeWidth: 2.5,
                                      color: AppTheme.amberPrimary,
                                    ),
                                  )
                                else if (!track.hasOfflineFile &&
                                    track.hasOnlineSource)
                                  IconButton(
                                    tooltip: 'تحميل أوفلاين',
                                    icon: const Icon(
                                      Icons.download_rounded,
                                      color: AppTheme.amberLight,
                                    ),
                                    onPressed: () async {
                                      final ok =
                                          await widget.library.downloadTrack(track);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(ok
                                                ? 'تم حفظ "${track.title}" أوفلاين ✓'
                                                : 'تعذر التحميل، تحقق من الاتصال'),
                                          ),
                                        );
                                      }
                                    },
                                  )
                                else if (track.hasOfflineFile)
                                  IconButton(
                                    tooltip: 'حذف النسخة الأوفلاين',
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 20,
                                      color: AppTheme.textSecondary,
                                    ),
                                    onPressed: () =>
                                        widget.library.deleteOfflineTrack(track),
                                  ),
                                IconButton(
                                  icon: Icon(
                                    isFav
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 20,
                                    color: isFav
                                        ? AppTheme.roseAccent
                                        : AppTheme.textSecondary,
                                  ),
                                  onPressed: () =>
                                      widget.library.toggleFavorite(track.id),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: filtered.length,
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 90)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
